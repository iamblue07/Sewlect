abstract final class ApiHeaders {
  static const authorization = 'Authorization';
  static const correlationId = 'X-Correlation-Id';

  static String bearer(String accessToken) => 'Bearer $accessToken';
}
