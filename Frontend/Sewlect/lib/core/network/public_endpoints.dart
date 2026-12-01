import 'package:dio/dio.dart';
import 'package:sewlect/core/network/endpoint_pattern.dart';

abstract final class PublicEndpoints {
  static const all = [
    EndpointPattern.post('/auth/register'),
    EndpointPattern.post('/auth/login'),
    EndpointPattern.post('/auth/refresh'),
    EndpointPattern.get('/public/**'),
  ];

  static bool contains(RequestOptions options) =>
      all.any((endpoint) => endpoint.matches(options));
}
