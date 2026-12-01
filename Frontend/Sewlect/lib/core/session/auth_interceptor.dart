import 'dart:io';

import 'package:dio/dio.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/network/api_headers.dart';
import 'package:sewlect/core/network/public_endpoints.dart';
import 'package:sewlect/core/session/session_refresh_coordinator.dart';

final class AuthInterceptor extends Interceptor {
  new({required this._coordinator, required this._retryClient});

  static const _sentAccessTokenKey = 'sewlect.auth.sentAccessToken';
  static const _retriedKey = 'sewlect.auth.retried';

  final SessionRefreshCoordinator _coordinator;
  final Dio _retryClient;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    options.headers.remove(ApiHeaders.authorization);
    if (PublicEndpoints.contains(options)) {
      handler.next(options);
      return;
    }
    try {
      final accessToken = await _coordinator.accessTokenForRequest();
      options.headers[ApiHeaders.authorization] = ApiHeaders.bearer(
        accessToken,
      );
      options.extra[_sentAccessTokenKey] = accessToken;
      handler.next(options);
    } on AppFailure catch (failure) {
      handler.reject(DioException(requestOptions: options, error: failure));
    }
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final sentAccessToken = options.extra[_sentAccessTokenKey];
    if (err.response?.statusCode != HttpStatus.unauthorized ||
        sentAccessToken is! String ||
        options.extra[_retriedKey] == true) {
      handler.next(err);
      return;
    }
    try {
      await _coordinator.recoverFromRejection(sentAccessToken);
      final retried = await _retryClient.fetch<Object?>(
        options.copyWith(extra: {...options.extra, _retriedKey: true}),
      );
      handler.resolve(retried);
    } on AppFailure catch (failure) {
      handler.next(
        DioException(
          requestOptions: options,
          response: err.response,
          error: failure,
        ),
      );
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }
}
