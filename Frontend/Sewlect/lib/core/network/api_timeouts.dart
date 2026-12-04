import 'package:dio/dio.dart';
import 'package:sewlect/core/network/endpoint_pattern.dart';

abstract final class ApiTimeouts {
  static const connect = Duration(seconds: 10);
  static const defaultReceive = Duration(seconds: 30);
  static const feed = Duration(seconds: 60);
  static const promptSearch = Duration(seconds: 60);
  static const storageUpload = Duration(seconds: 60);
  static const stylistTurn = Duration(seconds: 60);

  static const List<(EndpointPattern, Duration)> receiveByEndpoint = [
    (EndpointPattern.get('/feed'), feed),
    (EndpointPattern.post('/outfits/prompt'), promptSearch),
    (EndpointPattern.post('/stylist/conversations/**'), stylistTurn),
  ];

  static Duration receiveFor(RequestOptions options) {
    for (final (endpoint, timeout) in receiveByEndpoint) {
      if (endpoint.matches(options)) {
        return timeout;
      }
    }
    return defaultReceive;
  }
}
