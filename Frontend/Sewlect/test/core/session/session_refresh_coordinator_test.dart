import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/network/guard_api_call.dart';
import 'package:sewlect/core/session/auth_interceptor.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/core/session/session_refresh_coordinator.dart';
import 'package:sewlect/core/session/session_state.dart';
import 'package:sewlect/core/session/signed_out_reason.dart';
import 'package:sewlect/core/session/token_pair.dart';
import 'package:sewlect/core/session/token_store.dart';
import 'package:sewlect/core/session/token_store_provider.dart';

import '../../helpers/fake_http_adapter.dart';

void main() {
  const mePath = '/api/v1/users/me';
  const refreshPath = '/api/v1/auth/refresh';

  late FakeHttpAdapter adapter;
  late TokenStore store;
  late ProviderContainer container;
  late Dio dio;
  late FakeHandler protectedHandler;
  late FakeHandler refreshHandler;
  var rotation = 0;

  TokenPair pair(
    String access, {
    Duration validFor = const Duration(minutes: 15),
  }) => TokenPair(
    accessToken: access,
    refreshToken: 'refresh-$access',
    accessExpiresAt: DateTime.now().toUtc().add(validFor),
  );

  Future<TokenPair> refreshThroughApi(String refreshToken) =>
      guardApiCall(() async {
        final bare = Dio(BaseOptions(baseUrl: 'http://api.test'))
          ..httpClientAdapter = adapter;
        final response = await bare.post<Map<String, Object?>>(
          refreshPath,
          data: {'refreshToken': refreshToken},
        );
        final body = response.data!;
        return TokenPair.received(
          accessToken: body['accessToken']! as String,
          refreshToken: body['refreshToken']! as String,
          expiresIn: body['expiresIn']! as int,
        );
      });

  String? bearerOf(RequestOptions options) =>
      options.headers['Authorization'] as String?;

  setUp(() async {
    rotation = 0;
    FlutterSecureStorage.setMockInitialValues({});
    store = TokenStore(const FlutterSecureStorage());
    container = ProviderContainer.test(
      overrides: [tokenStoreProvider.overrideWithValue(store)],
    );
    await container
        .read(sessionControllerProvider.notifier)
        .establish(pair('old'));

    protectedHandler = (options) async => bearerOf(options) == 'Bearer old'
        ? FakeHttpAdapter.errorBody(401)
        : FakeHttpAdapter.json(200, {'id': 'me'});
    refreshHandler = (options) async {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      rotation++;
      return FakeHttpAdapter.json(200, {
        'accessToken': 'new-$rotation',
        'refreshToken': 'refresh-new-$rotation',
        'tokenType': 'Bearer',
        'expiresIn': 900,
      });
    };
    adapter = FakeHttpAdapter(
      (options) => options.path == refreshPath
          ? refreshHandler(options)
          : protectedHandler(options),
    );

    final coordinator = SessionRefreshCoordinator(
      store: store,
      refresh: refreshThroughApi,
      onSessionEnded: () => container
          .read(sessionControllerProvider.notifier)
          .end(reason: SignedOutReason.expired),
    );
    dio = Dio(BaseOptions(baseUrl: 'http://api.test'))
      ..httpClientAdapter = adapter;
    dio.interceptors.add(
      AuthInterceptor(coordinator: coordinator, retryClient: dio),
    );
  });

  Future<Response<Object?>> getMe() =>
      guardApiCall(() => dio.get<Object?>(mePath));

  test('parallel 401s cause exactly one refresh', () async {
    protectedHandler = (options) async {
      await Future<void>.delayed(const Duration(milliseconds: 5));
      return bearerOf(options) == 'Bearer old'
          ? FakeHttpAdapter.errorBody(401)
          : FakeHttpAdapter.json(200, {'id': 'me'});
    };

    final responses = await Future.wait([for (var i = 0; i < 5; i++) getMe()]);

    expect(responses.map((r) => r.statusCode), everyElement(200));
    expect(adapter.countOf('POST', refreshPath), 1);
    expect((await store.read())!.accessToken, 'new-1');
    expect(
      adapter.requests
          .where((r) => r.path == mePath && bearerOf(r) != 'Bearer old')
          .map(bearerOf),
      everyElement('Bearer new-1'),
    );
  });

  test('an expired access token is refreshed before sending', () async {
    await store.write(pair('old', validFor: const Duration(seconds: 10)));

    final response = await getMe();

    expect(response.statusCode, 200);
    expect(adapter.countOf('POST', refreshPath), 1);
    expect(adapter.countOf('GET', mePath), 1);
    expect(bearerOf(adapter.requests.last), 'Bearer new-1');
  });

  test('a 401 after another refresh retries with the new token', () async {
    protectedHandler = (options) async {
      if (bearerOf(options) == 'Bearer old') {
        await store.write(pair('rotated-elsewhere'));
        return FakeHttpAdapter.errorBody(401);
      }
      return FakeHttpAdapter.json(200, {'id': 'me'});
    };

    final response = await getMe();

    expect(response.statusCode, 200);
    expect(adapter.countOf('POST', refreshPath), 0);
    expect(bearerOf(adapter.requests.last), 'Bearer rotated-elsewhere');
  });

  test('a 401 on refresh ends the session', () async {
    refreshHandler = (_) async => FakeHttpAdapter.errorBody(401);

    final results = await Future.wait([
      for (var i = 0; i < 3; i++)
        getMe().then<Object>((r) => r, onError: (Object e) => e),
    ]);

    expect(results, everyElement(isA<UnauthenticatedFailure>()));
    expect(adapter.countOf('POST', refreshPath), 1);
    expect(
      container.read(sessionControllerProvider),
      const SessionState.signedOut(reason: SignedOutReason.expired),
    );
    expect(await store.read(), isNull);
  });

  test('a network failure on refresh keeps the session', () async {
    refreshHandler = (_) async =>
        throw const SocketException('Network is unreachable');

    await expectLater(getMe(), throwsA(isA<NetworkFailure>()));

    expect(container.read(sessionControllerProvider), isA<SessionSignedIn>());
    expect((await store.read())!.accessToken, 'old');
  });

  test('a 429 or 5xx on refresh keeps the session', () async {
    for (final status in [429, 502, 503]) {
      refreshHandler = (_) async => FakeHttpAdapter.errorBody(status);

      await expectLater(getMe(), throwsA(isNot(isA<UnauthenticatedFailure>())));
      expect(container.read(sessionControllerProvider), isA<SessionSignedIn>());
      expect((await store.read())!.accessToken, 'old');
    }
  });

  test('the retry after a refresh happens once', () async {
    protectedHandler = (_) async => FakeHttpAdapter.errorBody(401);

    await expectLater(getMe(), throwsA(isA<UnauthenticatedFailure>()));

    expect(adapter.countOf('GET', mePath), 2);
    expect(adapter.countOf('POST', refreshPath), 1);
  });

  test('public endpoints never get a Bearer header', () async {
    adapter.handler = (_) async => FakeHttpAdapter.json(200, {});

    for (final (method, path) in [
      ('POST', '/api/v1/auth/register'),
      ('POST', '/api/v1/auth/login'),
      ('POST', refreshPath),
      ('GET', '/api/v1/public/outfits/abc'),
    ]) {
      await dio.request<Object?>(
        path,
        options: Options(
          method: method,
          headers: {'Authorization': 'Bearer stale'},
        ),
      );
      expect(bearerOf(adapter.requests.last), isNull, reason: path);
    }
    await dio.get<Object?>(mePath);
    expect(bearerOf(adapter.requests.last), 'Bearer old');
  });

  test('a protected call without a session fails as unauthenticated', () async {
    await container
        .read(sessionControllerProvider.notifier)
        .end(reason: SignedOutReason.signedOutByUser);

    await expectLater(getMe(), throwsA(isA<UnauthenticatedFailure>()));
    expect(adapter.requests, isEmpty);
  });

  test('a 401 on a public endpoint is not retried', () async {
    adapter.handler = (_) async => FakeHttpAdapter.errorBody(401);

    await expectLater(
      guardApiCall(() => dio.post<Object?>('/api/v1/auth/login')),
      throwsA(isA<UnauthenticatedFailure>()),
    );
    expect(adapter.requests, hasLength(1));
    expect(container.read(sessionControllerProvider), isA<SessionSignedIn>());
  });
}
