import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/session/auth_response_tokens.dart';
import 'package:sewlect_api/sewlect_api.dart';

void main() {
  test('a response becomes a token pair expiring after expiresIn', () {
    final now = DateTime.utc(2026, 11, 30, 12);

    final pair = withClock(
      Clock.fixed(now),
      () => const AuthResponse(
        accessToken: 'access',
        refreshToken: 'refresh',
        tokenType: 'Bearer',
        expiresIn: 900,
      ).toTokenPair(),
    );

    expect(pair.accessToken, 'access');
    expect(pair.refreshToken, 'refresh');
    expect(pair.accessExpiresAt, now.add(const Duration(minutes: 15)));
  });
}
