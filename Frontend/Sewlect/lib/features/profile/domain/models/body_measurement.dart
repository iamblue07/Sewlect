import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/profile/domain/enums/measurement_issue.dart';
import 'package:sewlect/features/profile/domain/enums/measurement_kind.dart';

part 'body_measurement.freezed.dart';

@Freezed(
  copyWith: false,
  map: FreezedMapOptions.none,
  when: FreezedWhenOptions.none,
)
abstract class BodyMeasurement with _$BodyMeasurement {
  factory(String input, MeasurementKind kind) {
    if (validate(input, kind) case final issue?) {
      throw ArgumentError.value(input, 'input', issue.name);
    }
    return BodyMeasurement._valid(value: _parse(input)!, kind: kind);
  }

  const factory _valid({required double value, required MeasurementKind kind}) =
      _BodyMeasurement;

  static const maxDecimals = 1;

  static final _number = RegExp(r'^\d+(?:[.,](\d+))?$');

  static MeasurementIssue? validate(String input, MeasurementKind kind) {
    final match = _number.firstMatch(input.trim());
    if (match == null) {
      return MeasurementIssue.invalidNumber;
    }
    if ((match.group(1)?.length ?? 0) > maxDecimals) {
      return MeasurementIssue.tooPrecise;
    }
    final value = _parse(input)!;
    return value > 0 && value <= kind.max ? null : MeasurementIssue.outOfRange;
  }

  static MeasurementIssue? validateOptional(
    String input,
    MeasurementKind kind,
  ) => input.trim().isEmpty ? null : validate(input, kind);

  static double? parseOptional(String input, MeasurementKind kind) =>
      input.trim().isEmpty ? null : BodyMeasurement(input, kind).value;

  static String format(double? value) => switch (value) {
    null => '',
    final whole when whole == whole.roundToDouble() => whole.toInt().toString(),
    final fraction => fraction.toString(),
  };

  static double? _parse(String input) =>
      double.tryParse(input.trim().replaceAll(',', '.'));
}
