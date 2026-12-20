import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/l10n/countdown_format.dart';

void main() {
  test('nothing left', () {
    expect(formatCountdown(Duration.zero), '0:00:00');
  });

  test('under a minute', () {
    expect(formatCountdown(const Duration(seconds: 59)), '0:00:59');
  });

  test('hours, minutes and seconds', () {
    expect(
      formatCountdown(const Duration(hours: 1, minutes: 5, seconds: 3)),
      '1:05:03',
    );
  });

  test('more than ten hours keeps every hour', () {
    expect(
      formatCountdown(const Duration(hours: 12, minutes: 30, seconds: 9)),
      '12:30:09',
    );
  });
}
