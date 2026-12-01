import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/network/endpoint_pattern.dart';
import 'package:sewlect/core/network/public_endpoints.dart';

void main() {
  RequestOptions request(String method, String path) => RequestOptions(
    method: method,
    path: path,
    baseUrl: 'http://10.0.2.2:8080',
  );

  test('matches method and path below the API base path', () {
    const pattern = EndpointPattern.get('/feed');

    expect(pattern.matches(request('GET', '/api/v1/feed')), isTrue);
    expect(pattern.matches(request('POST', '/api/v1/feed')), isFalse);
    expect(pattern.matches(request('GET', '/api/v1/feed/reset')), isFalse);
  });

  test('a trailing ** matches any deeper path', () {
    const pattern = EndpointPattern.get('/public/**');

    expect(pattern.matches(request('GET', '/api/v1/public/outfits/1')), isTrue);
    expect(pattern.matches(request('GET', '/api/v1/outfits/1')), isFalse);
  });

  test('the public endpoints are exactly the open auth calls and /public', () {
    for (final (method, path) in [
      ('POST', '/api/v1/auth/register'),
      ('POST', '/api/v1/auth/login'),
      ('POST', '/api/v1/auth/refresh'),
      ('GET', '/api/v1/public/outfits/abc'),
    ]) {
      expect(PublicEndpoints.contains(request(method, path)), isTrue);
    }
    for (final (method, path) in [
      ('POST', '/api/v1/auth/logout'),
      ('GET', '/api/v1/users/me'),
      ('GET', '/api/v1/outfits/abc'),
    ]) {
      expect(PublicEndpoints.contains(request(method, path)), isFalse);
    }
  });
}
