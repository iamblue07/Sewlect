import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/features/profile/profile.dart';

void main() {
  group('DisplayName', () {
    test('trims and accepts 1 to 40 characters', () {
      expect(DisplayName('  Daniel ').value, 'Daniel');
      expect(DisplayName.validate('a' * 40), isNull);
    });

    test('rejects empty and too long names', () {
      expect(DisplayName.validate('   '), DisplayNameIssue.empty);
      expect(DisplayName.validate('a' * 41), DisplayNameIssue.tooLong);
    });
  });

  group('BirthDate', () {
    final today = DateTime(2026, 12, 1, 10);

    BirthDateIssue? validate(String input) =>
        withClock(Clock.fixed(today), () => BirthDate.validate(input));

    test('parses DD/MM/YYYY into a UTC date', () {
      final date = withClock(Clock.fixed(today), () => BirthDate('29/02/2000'));

      expect(date.value, DateTime.utc(2000, 2, 29));
    });

    test('rejects the wrong format', () {
      expect(validate(''), BirthDateIssue.empty);
      expect(validate('1/2/2000'), BirthDateIssue.invalidFormat);
      expect(validate('2000-02-01'), BirthDateIssue.invalidFormat);
    });

    test('rejects impossible dates', () {
      expect(validate('31/04/2000'), BirthDateIssue.impossibleDate);
      expect(validate('29/02/2001'), BirthDateIssue.impossibleDate);
      expect(validate('00/01/2000'), BirthDateIssue.impossibleDate);
    });

    test('must be before today', () {
      expect(validate('30/11/2026'), isNull);
      expect(validate('01/12/2026'), BirthDateIssue.notInPast);
      expect(validate('02/12/2030'), BirthDateIssue.notInPast);
    });
  });

  group('BodyMeasurement', () {
    test('accepts values in range with at most one decimal', () {
      expect(BodyMeasurement('182.5', MeasurementKind.height).value, 182.5);
      expect(BodyMeasurement('27,5', MeasurementKind.footLength).value, 27.5);
      expect(BodyMeasurement.validate('500', MeasurementKind.weight), isNull);
    });

    test('rejects ranges, decimals and non-numbers', () {
      expect(
        BodyMeasurement.validate('0', MeasurementKind.height),
        MeasurementIssue.outOfRange,
      );
      expect(
        BodyMeasurement.validate('300.1', MeasurementKind.height),
        MeasurementIssue.outOfRange,
      );
      expect(
        BodyMeasurement.validate('50.5', MeasurementKind.footLength),
        MeasurementIssue.outOfRange,
      );
      expect(
        BodyMeasurement.validate('70.25', MeasurementKind.weight),
        MeasurementIssue.tooPrecise,
      );
      expect(
        BodyMeasurement.validate('-3', MeasurementKind.weight),
        MeasurementIssue.invalidNumber,
      );
      expect(
        BodyMeasurement.validate('abc', MeasurementKind.weight),
        MeasurementIssue.invalidNumber,
      );
    });
  });

  group('BudgetScale', () {
    test('maps stops to euros and the last stop to no limit', () {
      expect(BudgetScale.stops, 39);
      expect(BudgetScale.valueAt(0), 30);
      expect(BudgetScale.valueAt(12), 150);
      expect(BudgetScale.valueAt(37), 400);
      expect(BudgetScale.valueAt(BudgetScale.noLimitIndex), isNull);
      expect(BudgetScale.indexOf(150), 12);
      expect(BudgetScale.indexOf(null), BudgetScale.noLimitIndex);
    });

    test('the piece cap is the budget times 1.1, rounded', () {
      expect(BudgetScale.pieceCapFor(150), 165);
      expect(BudgetScale.pieceCapFor(30), 33);
      expect(BudgetScale.pieceCapFor(45 + 5), 55);
    });
  });
}
