import 'dart:math';

import 'package:clock/clock.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sewlect/core/config/app_environment.dart';
import 'package:sewlect/core/config/app_environment_provider.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/network/api_dio_factory.dart';
import 'package:sewlect/core/network/api_dio_provider.dart';
import 'package:sewlect/core/network/guard_api_call.dart';
import 'package:sewlect/core/network/sewlect_api_provider.dart';
import 'package:sewlect/core/network/unauthenticated_dio_provider.dart';
import 'package:sewlect/core/session/auth_response_tokens.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/core/session/session_state.dart';
import 'package:sewlect/core/session/signed_out_reason.dart';
import 'package:sewlect/core/session/token_pair.dart';
import 'package:sewlect/core/session/token_store.dart';
import 'package:sewlect/core/session/token_store_provider.dart';
import 'package:sewlect_api/sewlect_api.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const password = 'it-Passw0rd-sewlect';
  final environment = AppEnvironment.fromDartDefines();

  late ProviderContainer container;
  late _PathCounter refreshes;
  late _PathCounter meRequests;

  SewlectApi api() => container.read(sewlectApiProvider);
  TokenStore store() => container.read(tokenStoreProvider);
  SessionState session() => container.read(sessionControllerProvider);

  setUp(() async {
    refreshes = _PathCounter('/auth/refresh');
    meRequests = _PathCounter('/users/me');
    final unauthenticated = ApiDioFactory.create(environment.apiOrigin)
      ..interceptors.add(refreshes);
    container = ProviderContainer(
      overrides: [
        appEnvironmentProvider.overrideWithValue(environment),
        unauthenticatedDioProvider.overrideWithValue(unauthenticated),
      ],
    );
    addTearDown(container.dispose);
    await store().clear();
    container.read(apiDioProvider).interceptors.add(meRequests);
  });

  Future<void> deleteAccount(String email) async {
    const body = DeleteAccountRequest(password: password);
    if (await store().read() != null) {
      await api().account.deleteAccount(body: body);
      return;
    }
    final dio = ApiDioFactory.create(environment.apiOrigin);
    try {
      final unauthenticated = SewlectApi(dio);
      final tokens = await unauthenticated.authentication.login(
        body: LoginRequest(email: email, password: password),
      );
      await unauthenticated.account.deleteAccount(
        body: body,
        options: Options(
          headers: {'Authorization': 'Bearer ${tokens.accessToken}'},
        ),
      );
    } finally {
      dio.close();
    }
  }

  Future<String> registerAccount() async {
    final email = _throwawayEmail();
    final response = await guardApiCall(
      () => api().authentication.register(
        body: RegisterRequest(email: email, password: password),
      ),
    );
    await container
        .read(sessionControllerProvider.notifier)
        .establish(response.toTokenPair());
    addTearDown(() => deleteAccount(email));
    return email;
  }

  Future<AccountResponse> getMe() =>
      guardApiCall(() => api().account.getAccount());

  Future<TokenPair> storedPair() async => (await store().read())!;

  testWidgets('a session round trip reaches a protected endpoint', (_) async {
    final email = await registerAccount();

    expect(session(), const SessionState.signedIn());
    expect(await store().read(), isNotNull);
    expect((await getMe()).email, email);
  });

  testWidgets('parallel rejections share exactly one refresh', (_) async {
    await registerAccount();
    final pair = await storedPair();
    await store().write(pair.copyWith(accessToken: '${pair.accessToken}x'));

    final results = await Future.wait(List.generate(5, (_) => getMe()));

    expect(results, hasLength(5));
    expect(refreshes.count, 1);
    expect((await storedPair()).refreshToken, isNot(pair.refreshToken));
  });

  testWidgets('an expired access token is refreshed before sending', (_) async {
    await registerAccount();
    final pair = await storedPair();
    await store().write(
      pair.copyWith(
        accessExpiresAt: clock.now().toUtc().subtract(
          const Duration(minutes: 1),
        ),
      ),
    );

    await getMe();

    expect(refreshes.count, 1);
    expect(meRequests.count, 1);
  });

  testWidgets('presenting a used refresh token ends the session', (_) async {
    await registerAccount();
    final expired = clock.now().toUtc().subtract(const Duration(minutes: 1));
    final original = (await storedPair()).copyWith(accessExpiresAt: expired);
    await store().write(original);
    await getMe();
    expect((await storedPair()).refreshToken, isNot(original.refreshToken));

    await store().write(original);

    await expectLater(getMe(), throwsA(isA<UnauthenticatedFailure>()));
    expect(
      session(),
      const SessionState.signedOut(reason: SignedOutReason.expired),
    );
    expect(await store().read(), isNull);
  });

  testWidgets('backend errors map to their failures', (_) async {
    final invalid = guardApiCall(
      () => api().authentication.register(
        body: RegisterRequest(email: _throwawayEmail(), password: 'short'),
      ),
    );
    await expectLater(
      invalid,
      throwsA(
        isA<ValidationFailure>()
            .having((f) => f.fieldErrors, 'fieldErrors', contains('password'))
            .having((f) => f.correlationId, 'correlationId', isNotEmpty),
      ),
    );

    await registerAccount();
    final missing = guardApiCall(
      () => api().products.getProduct(productId: _uuid()),
    );
    await expectLater(missing, throwsA(isA<NotFoundFailure>()));
  });
}

final class _PathCounter extends Interceptor {
  new(this._suffix);

  final String _suffix;
  int count = 0;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.uri.path.endsWith(_suffix)) {
      count++;
    }
    handler.next(options);
  }
}

String _throwawayEmail() => 'it-${_uuid()}@sewlect.test';

String _uuid() {
  final random = Random.secure();
  final hex = List.generate(
    32,
    (_) => random.nextInt(16).toRadixString(16),
  ).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-4'
      '${hex.substring(13, 16)}-a${hex.substring(17, 20)}-'
      '${hex.substring(20)}';
}
