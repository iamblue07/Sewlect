import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/core/session/signed_out_reason.dart';
import 'package:sewlect/core/session/token_pair.dart';
import 'package:sewlect/core/session/token_store.dart';
import 'package:sewlect/core/session/token_store_provider.dart';
import 'package:sewlect/features/profile/data/repositories/account_repository_provider.dart';
import 'package:sewlect/features/profile/profile.dart';

import '../../../../helpers/fake_account_repository.dart';

void main() {
  final pair = TokenPair(
    accessToken: 'access',
    refreshToken: 'refresh',
    accessExpiresAt: DateTime.utc(2030),
  );

  late FakeAccountRepository repository;
  late ProviderContainer container;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    repository = FakeAccountRepository();
    container = ProviderContainer.test(
      overrides: [
        tokenStoreProvider.overrideWithValue(
          TokenStore(const FlutterSecureStorage()),
        ),
        accountRepositoryProvider.overrideWithValue(repository),
      ],
    )..listen(currentAccountProvider, (_, _) {});
  });

  SessionController session() =>
      container.read(sessionControllerProvider.notifier);

  test('has no account while signed out', () async {
    await Future<void>.delayed(Duration.zero);

    expect(
      container.read(currentAccountProvider),
      const AsyncData<Account?>(null),
    );
    expect(repository.calls, 0);
  });

  test('loads the account once signed in', () async {
    await session().establish(pair);

    expect(await container.read(currentAccountProvider.future), testAccount());
    expect(repository.calls, 1);
  });

  test('clears the account when the session ends', () async {
    await session().establish(pair);
    await container.read(currentAccountProvider.future);

    await session().end(reason: SignedOutReason.expired);

    expect(
      container.read(currentAccountProvider),
      const AsyncData<Account?>(null),
    );
  });

  test('keeps a failure without retrying on its own', () async {
    repository.answer = () async => throw const AppFailure.network();

    await session().establish(pair);
    await Future<void>.delayed(const Duration(milliseconds: 50));

    final state = container.read(currentAccountProvider);
    expect(state.error, isA<NetworkFailure>());
    expect(repository.calls, 1);
  });

  test('refresh retries and recovers', () async {
    repository.answer = () async => throw const AppFailure.network();
    await session().establish(pair);
    await Future<void>.delayed(Duration.zero);

    repository.answer = null;
    await container.read(currentAccountProvider.notifier).refresh();

    expect(container.read(currentAccountProvider).value, testAccount());
    expect(repository.calls, 2);
  });

  test('refresh completes quietly when the retry fails', () async {
    repository.answer = () async => throw const AppFailure.network();
    await session().establish(pair);

    await container.read(currentAccountProvider.notifier).refresh();

    expect(container.read(currentAccountProvider).hasError, isTrue);
  });
}
