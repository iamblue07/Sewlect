import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/network/api_timeouts.dart';

void main() {
  RequestOptions request(
    String method,
    String path, {
    Map<String, Object?> query = const {},
  }) => RequestOptions(
    method: method,
    path: path,
    baseUrl: 'http://10.0.2.2:8080',
    queryParameters: query,
  );

  test('the feed gets the long timeout, with or without a cursor', () {
    expect(ApiTimeouts.receiveFor(request('GET', '/api/v1/feed')), 60.seconds);
    expect(
      ApiTimeouts.receiveFor(
        request('GET', '/api/v1/feed', query: {'cursor': 'abc'}),
      ),
      60.seconds,
    );
  });

  test('prompt search gets its own timeout', () {
    expect(
      ApiTimeouts.receiveFor(request('POST', '/api/v1/outfits/prompt')),
      60.seconds,
    );
  });

  test('stylist turns get their own timeout, reads do not', () {
    for (final path in [
      '/api/v1/stylist/conversations',
      '/api/v1/stylist/conversations/c1/messages',
      '/api/v1/stylist/conversations/c1/proposal',
    ]) {
      expect(
        ApiTimeouts.receiveFor(request('POST', path)),
        ApiTimeouts.stylistTurn,
        reason: path,
      );
    }
    expect(
      ApiTimeouts.receiveFor(
        request('GET', '/api/v1/stylist/conversations/c1/results'),
      ),
      ApiTimeouts.defaultReceive,
    );
  });

  test('everything else gets the short default', () {
    for (final (method, path) in [
      ('POST', '/api/v1/feed/reset'),
      ('GET', '/api/v1/outfits/prompt'),
      ('GET', '/api/v1/users/me'),
      ('GET', '/api/v1/outfits/abc/rails'),
    ]) {
      expect(
        ApiTimeouts.receiveFor(request(method, path)),
        ApiTimeouts.defaultReceive,
        reason: '$method $path',
      );
    }
  });

  test('the feed and prompt timeouts meet the latency budget', () {
    expect(ApiTimeouts.feed, greaterThanOrEqualTo(60.seconds));
    expect(ApiTimeouts.promptSearch, greaterThanOrEqualTo(60.seconds));
    expect(ApiTimeouts.defaultReceive, lessThan(ApiTimeouts.promptSearch));
  });
}

extension on int {
  Duration get seconds => Duration(seconds: this);
}
