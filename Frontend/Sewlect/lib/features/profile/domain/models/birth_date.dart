import 'package:clock/clock.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/profile/domain/enums/birth_date_issue.dart';

part 'birth_date.freezed.dart';

@Freezed(
  copyWith: false,
  map: FreezedMapOptions.none,
  when: FreezedWhenOptions.none,
)
abstract class BirthDate with _$BirthDate {
  factory(String input) {
    if (validate(input) case final issue?) {
      throw ArgumentError.value(input, 'input', issue.name);
    }
    return BirthDate._valid(value: _parse(input.trim())!);
  }

  const factory _valid({required DateTime value}) = _BirthDate;

  static final _format = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$');

  static String format(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/'
      '${date.year.toString().padLeft(4, '0')}';

  static BirthDateIssue? validate(String input) {
    final text = input.trim();
    if (text.isEmpty) {
      return BirthDateIssue.empty;
    }
    if (!_format.hasMatch(text)) {
      return BirthDateIssue.invalidFormat;
    }
    final date = _parse(text);
    if (date == null) {
      return BirthDateIssue.impossibleDate;
    }
    final now = clock.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    return date.isBefore(today) ? null : BirthDateIssue.notInPast;
  }

  static DateTime? _parse(String text) {
    final match = _format.firstMatch(text);
    if (match == null) {
      return null;
    }
    final day = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final year = int.parse(match.group(3)!);
    final date = DateTime.utc(year, month, day);
    final real = date.year == year && date.month == month && date.day == day;
    return real ? date : null;
  }
}
