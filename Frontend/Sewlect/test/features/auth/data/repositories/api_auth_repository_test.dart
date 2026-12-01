import 'dart:convert';
import 'dart:io';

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
import 'package:sewlect/features/auth/data/repositories/api_auth_repository.dart';
import 'package:sewlect/features/auth/domain/models/email_address.dart';
import 'package:sewlect/features/auth/domain/models/password.dart';
import 'package:sewlect_api/sewlect_api.dart';

import '../../../../helpers/fake_http_adapter.dart';

void main() {
  const logoutPath = '/api/v1/auth/logout';
  final pair = TokenPair(
    accessToken: 'access',
    refreshToken: 'refresh',
    accessExpiresAt: DateTime.utc(2030),
  );

  late FakeHttpAdapter adapter;
  late TokenStore store;
  late ProviderContainer container;
  late ApiAuthRepository repository;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    store = TokenStore(const FlutterSecureStorage());
    container = ProviderContainer.test(
      overrides: [tokenStoreProvider.overrideWithValue(store)],
    );
    await container.read(sessionControllerProvider.notifier).establish(pair);
    adapter = FakeHttpAdapter((_) async => FakeHttpAdapter.json(204, null));
    final dio = Dio(BaseOptions(baseUrl: 'http://api.test'))
      ..httpClientAdapter = adapter;
    repository = ApiAuthRepository(
      client: AuthenticationClient(dio),
      tokenStore: store,
      session: container.read(sessionControllerProvider.notifier),
    );
  });

  void expectSignedOutByUser() {
    expect(
      container.read(sessionControllerProvider),
      const SessionState.signedOut(reason: SignedOutReason.signedOutByUser),
    );
  }

  group('signOut', () {
    test('revokes the stored refresh token and ends the session', () async {
      await repository.signOut();

      final request = adapter.requests.single;
      expect(request.path, logoutPath);
      expect(jsonDecode(request.data as String), {'refreshToken': 'refresh'});
      expectSignedOutByUser();
      expect(await store.read(), isNull);
    });

    test('ends the session when logout fails offline', () async {
      adapter.handler = (_) async =>
          throw const SocketException('Network is unreachable');

      await repository.signOut();

      expectSignedOutByUser();
      expect(await store.read(), isNull);
    });

    test('ends the session when the token was already revoked', () async {
      adapter.handler = (_) async => FakeHttpAdapter.errorBody(401);

      await repository.signOut();

      expectSignedOutByUser();
      expect(await store.read(), isNull);
    });

    test('ends the session without a call when nothing is stored', () async {
      await store.clear();

      await repository.signOut();

      expect(adapter.requests, isEmpty);
      expectSignedOutByUser();
    });
  });

  test('sign in sends the credentials and returns the pair', () async {
    adapter.handler = (_) async => FakeHttpAdapter.json(200, {
      'accessToken': 'a',
      'refreshToken': 'r',
      'tokenType': 'Bearer',
      'expiresIn': 900,
    });

    final result = await repository.signIn(
      EmailAddress('daniel@sewlect.app'),
      Password('pass1234'),
    );

    expect(jsonDecode(adapter.requests.single.data as String), {
      'email': 'daniel@sewlect.app',
      'password': 'pass1234',
    });
    expect(result.accessToken, 'a');
    expect(result.refreshToken, 'r');
  });

  test('a taken email on register is a conflict failure', () async {
    adapter.handler = (_) async => FakeHttpAdapter.errorBody(409);

    await expectLater(
      repository.register(
        EmailAddress('daniel@sewlect.app'),
        Password('pass1234'),
      ),
      throwsA(isA<ConflictFailure>()),
    );
  });
}
