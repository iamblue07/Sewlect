import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/feed/data/repositories/feed_search_repository_provider.dart';
import 'package:sewlect/features/feed/domain/models/search_prompt.dart';
import 'package:sewlect/features/feed/presentation/state/feed_entries.dart';
import 'package:sewlect/features/feed/presentation/state/feed_search_state.dart';
import 'package:sewlect/features/feed/presentation/state/feed_tuning.dart';
import 'package:sewlect/features/feed/presentation/state/search_stage.dart';
import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect/features/social/social.dart';

part 'feed_search_controller.g.dart';

@riverpod
class FeedSearchController extends _$FeedSearchController {
  final Set<String> _swung = {};
  final Map<String, Outfit> _toggled = {};
  final List<Timer> _stageTimers = [];
  int _run = 0;
  late final EngagementToggler _toggler = EngagementToggler(
    ref: ref,
    read: _engagementOf,
    write: _updateEngagement,
  );

  @override
  FeedSearchState build() {
    ref.onDispose(_cancelStages);
    listenToOutfitReplacements(ref, _replace);
    return const FeedSearchState.idle();
  }

  Future<void> search(
    SearchPrompt prompt, {
    required bool forSomeoneElse,
  }) async {
    final run = _supersede();
    state = FeedSearchState.searching(
      run: run,
      prompt: prompt,
      forSomeoneElse: forSomeoneElse,
      stage: SearchStage.reading,
    );
    _scheduleStages();
    try {
      final result = await ref
          .read(feedSearchRepositoryProvider)
          .search(prompt.value, forSomeoneElse: forSomeoneElse);
      if (!_isCurrent(run)) {
        return;
      }
      _cancelStages();
      final outfits = {
        for (final outfit in result.outfits) outfit.outfitId: outfit,
      };
      state = FeedSearchState.results(
        run: run,
        prompt: prompt,
        forSomeoneElse: forSomeoneElse,
        entries: FeedEntries.append(const [], outfits.values),
        fallback: result.fallback,
        relaxedRules: result.relaxedRules,
      );
    } on AppFailure catch (error) {
      if (!_isCurrent(run)) {
        return;
      }
      _cancelStages();
      state = FeedSearchState.failed(
        run: run,
        prompt: prompt,
        forSomeoneElse: forSomeoneElse,
        failure: error,
      );
    }
  }

  Future<void> retry() async {
    if (state case FeedSearchFailed(:final prompt, :final forSomeoneElse)) {
      await search(prompt, forSomeoneElse: forSomeoneElse);
    }
  }

  void reset() {
    _supersede();
    state = const FeedSearchState.idle();
  }

  Future<void> toggleLike(String outfitId) =>
      _toggler.toggle(outfitId, EngagementToggle.like);

  Future<void> toggleSave(String outfitId) =>
      _toggler.toggle(outfitId, EngagementToggle.save);

  bool hasSwung(String outfitId) => _swung.contains(outfitId);

  void markSwung(String outfitId) {
    _swung.add(outfitId);
  }

  int _supersede() {
    _cancelStages();
    _swung.clear();
    return ++_run;
  }

  bool _isCurrent(int run) => ref.mounted && run == _run;

  void _scheduleStages() {
    for (final stage in SearchStage.values.skip(1)) {
      _stageTimers.add(
        Timer(FeedTuning.searchStages[stage.index], () => _advanceTo(stage)),
      );
    }
  }

  void _advanceTo(SearchStage stage) {
    if (state case final FeedSearchInProgress searching) {
      state = searching.copyWith(stage: stage);
    }
  }

  void _cancelStages() {
    for (final timer in _stageTimers) {
      timer.cancel();
    }
    _stageTimers.clear();
  }

  void _replace(OutfitReplacement replacement) {
    if (state case final FeedSearchLoaded loaded) {
      final entries = FeedEntries.replace(loaded.entries, replacement);
      if (entries == null) {
        return;
      }
      if (_swung.remove(replacement.previousId)) {
        _swung.add(replacement.next.outfitId);
      }
      state = loaded.copyWith(entries: entries);
    }
  }

  Outfit? _shownOutfit(String outfitId) => switch (state) {
    FeedSearchLoaded(:final entries) => FeedEntries.outfitOf(entries, outfitId),
    _ => null,
  };

  Engagement? _engagementOf(String outfitId) =>
      _shownOutfit(outfitId)?.engagement;

  void _updateEngagement(
    String outfitId,
    Engagement Function(Engagement) change,
  ) {
    final outfit = _shownOutfit(outfitId) ?? _toggled[outfitId];
    if (outfit == null) {
      return;
    }
    final next = outfit.copyWith(engagement: change(outfit.engagement));
    _toggled[outfitId] = next;
    if (state case final FeedSearchLoaded loaded) {
      state = loaded.copyWith(
        entries: FeedEntries.withEngagement(loaded.entries, outfitId, change),
      );
    }
    ref.read(outfitReplacementsProvider.notifier).replace(outfitId, next);
  }
}
