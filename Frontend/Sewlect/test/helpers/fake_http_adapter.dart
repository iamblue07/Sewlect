import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

typedef FakeHandler = Future<ResponseBody> Function(RequestOptions options);

final class FakeHttpAdapter implements HttpClientAdapter {
  new(this.handler);

  FakeHandler handler;
  final List<RequestOptions> requests = [];

  int countOf(String method, String path) => requests
      .where((request) => request.method == method && request.path == path)
      .length;

  static ResponseBody json(
    int status,
    Object? body, {
    Map<String, String> headers = const {},
  }) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
      for (final MapEntry(:key, :value) in headers.entries) key: [value],
    },
  );

  static ResponseBody errorBody(
    int status, {
    String correlationId = 'body-correlation',
    String message = 'Server message',
    Map<String, String>? fieldErrors,
    String? code,
  }) => json(status, {
    'timestamp': '2026-11-30T13:16:20.731233119Z',
    'status': status,
    'error': 'Error',
    'message': message,
    'path': '/api/v1/test',
    'correlationId': correlationId,
    'fieldErrors': fieldErrors,
    'code': ?code,
  });

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}
