import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/profile/domain/enums/display_name_issue.dart';

part 'display_name.freezed.dart';

@Freezed(
  copyWith: false,
  map: FreezedMapOptions.none,
  when: FreezedWhenOptions.none,
)
abstract class DisplayName with _$DisplayName {
  factory(String input) {
    final normalized = input.trim();
    if (validate(normalized) case final issue?) {
      throw ArgumentError.value(input, 'input', issue.name);
    }
    return DisplayName._valid(value: normalized);
  }

  const factory _valid({required String value}) = _DisplayName;

  /// Mirrors `UserProfileUpdateRequest.displayName` in the API.
  static const maxLength = 40;

  static DisplayNameIssue? validate(String input) {
    final name = input.trim();
    if (name.isEmpty) {
      return DisplayNameIssue.empty;
    }
    return name.length > maxLength ? DisplayNameIssue.tooLong : null;
  }
}
