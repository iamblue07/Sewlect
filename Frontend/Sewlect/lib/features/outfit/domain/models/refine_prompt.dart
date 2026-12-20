import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/outfit/domain/enums/refine_prompt_issue.dart';

part 'refine_prompt.freezed.dart';

@Freezed(
  copyWith: false,
  map: FreezedMapOptions.none,
  when: FreezedWhenOptions.none,
)
abstract class RefinePrompt with _$RefinePrompt {
  factory(String input) {
    final normalized = input.trim();
    if (validate(normalized) case final issue?) {
      throw ArgumentError.value(input, 'input', issue.name);
    }
    return RefinePrompt._valid(value: normalized);
  }

  const factory _valid({required String value}) = _RefinePrompt;

  /// Mirrors `PromptRefinementRequest.prompt` in the API.
  static const maxLength = 1000;

  static RefinePromptIssue? validate(String input) {
    final text = input.trim();
    if (text.isEmpty) {
      return RefinePromptIssue.empty;
    }
    return text.length > maxLength ? RefinePromptIssue.tooLong : null;
  }
}
