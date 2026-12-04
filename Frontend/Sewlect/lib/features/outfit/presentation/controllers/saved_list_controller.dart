import 'dart:math' as math;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';
import 'package:sewlect/features/outfit/data/repositories/saved_outfits_repository_provider.dart';
import 'package:sewlect/features/outfit/domain/enums/saved_segment.dart';
import 'package:sewlect/features/outfit/domain/models/outfit.dart';
import 'package:sewlect/features/outfit/domain/models/outfit_list_page.dart';
import 'package:sewlect/features/outfit/presentation/controllers/outfit_replacements.dart';
import 'package:sewlect/features/outfit/presentation/state/outfit_replacement.dart';
import 'package:sewlect/features/outfit/presentation/state/saved_list_state.dart';
import 'package:sewlect/features/outfit/presentation/state/saved_tuning.dart';

part 'saved_list_controller.g.dart';

@Riverpod(retry: noAutomaticRetry)
class SavedListController extends _$SavedListController {
  int _generation = 0;
  bool _refreshing = false;
  bool _changedWhileLoading = false;

  @override
  Future<SavedListState> build(SavedSegment segment) async {
    _generation++;
    _refreshing = false;
    _changedWhileLoading = false;
    listenToOutfitReplacements(ref, _apply);
    final page = await _fetch(0);
    return _firstPage(page, stale: _changedWhileLoading);
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || current.loadMoreFailure != null) {
      return;
    }
    await _loadNext(current);
  }

  Future<void> retryLoadMore() async {
    final current = state.value;
    if (current != null) {
      await _loadNext(current);
    }
  }

  Future<void> refreshWhenShown() async {
    final current = state.value;
    if (current == null || !current.stale || _refreshing) {
      return;
    }
    _refreshing = true;
    state = AsyncData(current.copyWith(stale: false));
    try {
      final page = await _fetch(0);
      if (!ref.mounted) {
        return;
      }
      _generation++;
      state = AsyncData(_firstPage(page, stale: state.value?.stale ?? false));
    } on AppFailure catch (error) {
      if (!ref.mounted) {
        return;
      }
      _update((latest) => latest.copyWith(stale: true));
      ref.read(toastControllerProvider.notifier).showFailure(error);
    } finally {
      _refreshing = false;
    }
  }

  Future<OutfitListPage> _fetch(int pageIndex) {
    final repository = ref.read(savedOutfitsRepositoryProvider);
    return switch (segment) {
      SavedSegment.saved => repository.saved(
        pageIndex: pageIndex,
        size: SavedTuning.pageSize,
      ),
      SavedSegment.liked => repository.liked(
        pageIndex: pageIndex,
        size: SavedTuning.pageSize,
      ),
    };
  }

  SavedListState _firstPage(OutfitListPage page, {required bool stale}) =>
      SavedListState(
        outfits: _distinct(const [], page.outfits),
        totalCount: page.totalCount,
        nextPage: page.hasMore ? page.pageIndex + 1 : null,
        stale: stale,
      );

  Future<void> _loadNext(SavedListState current) async {
    final pageIndex = current.nextPage;
    if (current.loadingMore || pageIndex == null) {
      return;
    }
    final generation = _generation;
    state = AsyncData(
      current.copyWith(loadingMore: true, loadMoreFailure: null),
    );
    try {
      final page = await _fetch(pageIndex);
      if (!ref.mounted || generation != _generation) {
        return;
      }
      _update(
        (latest) => latest.copyWith(
          outfits: _distinct(latest.outfits, page.outfits),
          totalCount: page.totalCount,
          nextPage: page.hasMore ? pageIndex + 1 : null,
          loadingMore: false,
        ),
      );
    } on AppFailure catch (error) {
      if (!ref.mounted || generation != _generation) {
        return;
      }
      _update(
        (latest) => latest.copyWith(loadingMore: false, loadMoreFailure: error),
      );
    }
  }

  void _apply(OutfitReplacement replacement) {
    final next = replacement.next;
    if (replacement.previousId != next.outfitId) {
      return;
    }
    _changedWhileLoading = true;
    _update((latest) {
      final stale = latest.copyWith(stale: true);
      if (!latest.outfits.any((outfit) => outfit.outfitId == next.outfitId)) {
        return stale;
      }
      if (_belongs(next)) {
        return stale.copyWith(
          outfits: [
            for (final outfit in latest.outfits)
              if (outfit.outfitId == next.outfitId) next else outfit,
          ],
        );
      }
      final outfits = [
        for (final outfit in latest.outfits)
          if (outfit.outfitId != next.outfitId) outfit,
      ];
      final nextPage = latest.nextPage;
      return stale.copyWith(
        outfits: outfits,
        totalCount: math.max(0, latest.totalCount - 1),
        nextPage: nextPage == null
            ? null
            : math.min(nextPage, outfits.length ~/ SavedTuning.pageSize),
      );
    });
  }

  bool _belongs(Outfit outfit) => switch (segment) {
    SavedSegment.saved => outfit.engagement.savedByViewer,
    SavedSegment.liked => outfit.engagement.likedByViewer,
  };

  List<Outfit> _distinct(List<Outfit> existing, List<Outfit> added) {
    final ids = {for (final outfit in existing) outfit.outfitId};
    return [
      ...existing,
      for (final outfit in added)
        if (ids.add(outfit.outfitId)) outfit,
    ];
  }

  void _update(SavedListState Function(SavedListState latest) change) {
    final latest = state.value;
    if (!ref.mounted || latest == null) {
      return;
    }
    state = AsyncData(change(latest));
  }
}
