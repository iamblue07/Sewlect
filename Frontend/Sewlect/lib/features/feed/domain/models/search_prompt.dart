import 'package:freezed_annotation/freezed_annotation.dart';

part 'search_prompt.freezed.dart';

@Freezed(
  copyWith: false,
  map: FreezedMapOptions.none,
  when: FreezedWhenOptions.none,
)
abstract class SearchPrompt with _$SearchPrompt {
  const factory _valid({required String value}) = _SearchPrompt;

  /// Mirrors `PromptGenerationRequest.prompt` in the API.
  static const maxLength = 1000;

  static SearchPrompt? tryParse(String input) {
    final text = input.trim();
    return text.isEmpty || text.length > maxLength
        ? null
        : SearchPrompt._valid(value: text);
  }
}
