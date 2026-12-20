import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/session/token_pair.dart';

void main() {
  test('toString hides both tokens and keeps the expiry', () {
    final expiry = DateTime.utc(2026, 12, 19, 12);
    final pair = TokenPair(
      accessToken: 'access-secret',
      refreshToken: 'refresh-secret',
      accessExpiresAt: expiry,
    );

    final printed = pair.toString();

    expect(printed, isNot(contains('access-secret')));
    expect(printed, isNot(contains('refresh-secret')));
    expect(printed, contains('***'));
    expect(printed, contains('$expiry'));
  });
}
