import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/core/session/session_state.dart';
import 'package:sewlect/core/session/signed_out_reason.dart';
import 'package:sewlect/core/session/token_pair.dart';
import 'package:sewlect/core/session/token_store.dart';
import 'package:sewlect/core/session/token_store_provider.dart';
import 'package:sewlect/features/auth/auth.dart';
import 'package:sewlect/features/auth/data/repositories/api_account_security_repository.dart';
import 'package:sewlect/features/auth/presentation/controllers/change_password_controller.dart';
import 'package:sewlect/features/auth/presentation/controllers/delete_account_controller.dart';
import 'package:sewlect_api/sewlect_api.dart';

import '../../../../helpers/fake_http_adapter.dart';

void main() {
  final pair = TokenPair(
    accessToken: 'access',
    refreshToken: 'refresh',
    accessExpiresAt: DateTime.utc(2030),
  );
  const authBody = {
    'accessToken': 'new-access',
    'refreshToken': 'new-refresh',
    'tokenType': 'Bearer',
    'expiresIn': 900,
  };

  late FakeHttpAdapter adapter;
  late TokenStore store;
  late ProviderContainer container;
  late ApiAccountSecurityRepository repository;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    store = TokenStore(const FlutterSecureStorage());
    adapter = FakeHttpAdapter(
      (options) async => options.method == 'DELETE'
          ? FakeHttpAdapter.json(204, null)
          : FakeHttpAdapter.json(200, authBody),
    );
    final dio = Dio(BaseOptions(baseUrl: 'http://api.test'))
      ..httpClientAdapter = adapter;
    final client = AccountClient(dio);
    container = ProviderContainer.test(
      overrides: [
        tokenStoreProvider.overrideWithValue(store),
        accountSecurityRepositoryProvider.overrideWith(
          (ref) => ApiAccountSecurityRepository(
            client: client,
            session: ref.watch(sessionControllerProvider.notifier),
          ),
        ),
      ],
    );
    await container.read(sessionControllerProvider.notifier).establish(pair);
    repository = container.read(
      accountSecurityRepositoryProvider,
    ) as ApiAccountSecurityRepository;
  });

  SessionState session() => container.read(sessionControllerProvider);

  Object? body() => jsonDecode(adapter.requests.single.data as String);

  test('change password posts both and returns the new pair', () async {
    final result = await repository.changePassword(
      'old-pass1',
      Password('new-pass1'),
    );

    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.path, '/api/v1/users/me/password');
    expect(body(), {
      'currentPassword': 'old-pass1',
      'newPassword': 'new-pass1',
    });
    expect(result, isA<PasswordChangeAccepted>());
  });

  test('the controller stores the new pair', () async {
    final provider = changePasswordControllerProvider;
    container.listen(provider, (_, _) {});

    final changed = await container
        .read(provider.notifier)
        .submit(
          current: 'old-pass1',
          next: 'new-pass1',
          confirmation: 'new-pass1',
        );

    expect(changed, isTrue);
    expect((await store.read())?.refreshToken, 'new-refresh');
    expect(session(), const SessionState.signedIn());
  });

  test('a 400 on change is a wrong password', () async {
    adapter.handler = (_) async => FakeHttpAdapter.errorBody(400);

    final result = await repository.changePassword(
      'wrong',
      Password('new-pass1'),
    );

    expect(result, const PasswordChange.wrongPassword());
    expect((await store.read())?.refreshToken, 'refresh');
  });

  test('a 400 with field errors on change is a normal failure', () async {
    adapter.handler = (_) async => FakeHttpAdapter.errorBody(
      400,
      fieldErrors: {'newPassword': 'size must be between 8 and 72'},
    );
    final provider = changePasswordControllerProvider;
    container.listen(provider, (_, _) {});

    final changed = await container
        .read(provider.notifier)
        .submit(
          current: 'old-pass1',
          next: 'new-pass1',
          confirmation: 'new-pass1',
        );

    expect(changed, isFalse);
    expect(container.read(provider).currentWrong, isFalse);
    expect(container.read(provider).failure, isA<ValidationFailure>());
    expect((await store.read())?.refreshToken, 'refresh');
  });

  test('a new password equal to the current one is not sent', () async {
    final provider = changePasswordControllerProvider;
    container.listen(provider, (_, _) {});

    final changed = await container
        .read(provider.notifier)
        .submit(
          current: 'same-pass1',
          next: 'same-pass1',
          confirmation: 'same-pass1',
        );

    expect(changed, isFalse);
    expect(adapter.requests, isEmpty);
    expect(container.read(provider).unchanged, isTrue);
    expect(container.read(provider).currentWrong, isFalse);
  });

  test('the controller refuses bad input before sending', () async {
    final provider = changePasswordControllerProvider;
    container.listen(provider, (_, _) {});

    final changed = await container
        .read(provider.notifier)
        .submit(current: '', next: 'short', confirmation: 'other');

    expect(changed, isFalse);
    expect(adapter.requests, isEmpty);
    final state = container.read(provider);
    expect(state.currentMissing, isTrue);
    expect(state.newIssue, isNotNull);
    expect(state.mismatch, isTrue);
  });

  test('delete sends the password and ends the session', () async {
    final result = await repository.deleteAccount('pass1234');

    final request = adapter.requests.single;
    expect(request.method, 'DELETE');
    expect(request.path, '/api/v1/users/me');
    expect(body(), {'password': 'pass1234'});
    expect(result, AccountDeletion.deleted);
    expect(
      session(),
      const SessionState.signedOut(reason: SignedOutReason.accountDeleted),
    );
    expect(await store.read(), isNull);
  });

  test('a 400 on delete keeps the session', () async {
    adapter.handler = (_) async => FakeHttpAdapter.errorBody(400);
    final provider = deleteAccountControllerProvider;
    container.listen(provider, (_, _) {});

    final deleted = await container.read(provider.notifier).delete('wrong');

    expect(deleted, isFalse);
    expect(container.read(provider).wrongPassword, isTrue);
    expect(session(), const SessionState.signedIn());
    expect(await store.read(), isNotNull);
  });

  test('a 400 with field errors on delete is a normal failure', () async {
    adapter.handler = (_) async => FakeHttpAdapter.errorBody(
      400,
      fieldErrors: {'password': 'must not be blank'},
    );
    final provider = deleteAccountControllerProvider;
    container.listen(provider, (_, _) {});

    final deleted = await container.read(provider.notifier).delete('pass1234');

    expect(deleted, isFalse);
    expect(container.read(provider).wrongPassword, isFalse);
    expect(container.read(provider).failure, isA<ValidationFailure>());
    expect(session(), const SessionState.signedIn());
  });
}
