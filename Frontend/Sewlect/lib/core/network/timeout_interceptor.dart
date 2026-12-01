import 'package:dio/dio.dart';
import 'package:sewlect/core/network/api_timeouts.dart';

final class TimeoutInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.receiveTimeout = ApiTimeouts.receiveFor(options);
    handler.next(options);
  }
}
