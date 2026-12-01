import 'package:dio/dio.dart';
import 'package:sewlect/core/network/api_timeouts.dart';
import 'package:sewlect/core/network/timeout_interceptor.dart';

abstract final class ApiDioFactory {
  static Dio create(Uri apiOrigin) => Dio(
    BaseOptions(
      baseUrl: apiOrigin.toString(),
      connectTimeout: ApiTimeouts.connect,
      receiveTimeout: ApiTimeouts.defaultReceive,
    ),
  )..interceptors.add(TimeoutInterceptor());
}
