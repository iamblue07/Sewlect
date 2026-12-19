import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/feed/domain/enums/relaxed_rule.dart';
import 'package:sewlect/features/feed/domain/models/search_prompt.dart';
import 'package:sewlect/features/feed/presentation/state/feed_entry.dart';
import 'package:sewlect/features/feed/presentation/state/search_stage.dart';

part 'feed_search_state.freezed.dart';

@freezed
sealed class FeedSearchState with _$FeedSearchState {
  const factory idle() = FeedSearchIdle;

  const factory searching({
    required int run,
    required SearchPrompt prompt,
    required bool forSomeoneElse,
    required SearchStage stage,
  }) = FeedSearchInProgress;

  const factory results({
    required int run,
    required SearchPrompt prompt,
    required bool forSomeoneElse,
    required List<FeedEntry> entries,
    required bool fallback,
    @Default(<RelaxedRule>{}) Set<RelaxedRule> relaxedRules,
  }) = FeedSearchLoaded;

  const factory failed({
    required int run,
    required SearchPrompt prompt,
    required bool forSomeoneElse,
    required AppFailure failure,
  }) = FeedSearchFailed;
}
