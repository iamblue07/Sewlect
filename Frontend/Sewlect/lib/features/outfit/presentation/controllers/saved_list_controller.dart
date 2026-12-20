import 'dart:math' as math;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/paging/paged.dart';
import 'package:sewlect/core/paging/paged_list_state.dart';
import 'package:sewlect/core/paging/paged_loading.dart';
import 'package:sewlect/core/paging/paging_tuning.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';
import 'package:sewlect/features/outfit/data/repositories/saved_outfits_repository_provider.dart';
import 'package:sewlect/features/outfit/domain/enums/saved_segment.dart';
import 'package:sewlect/features/outfit/domain/models/outfit.dart';
import 'package:sewlect/features/outfit/presentation/controllers/outfit_replacements.dart';
import 'package:sewlect/features/outfit/presentation/state/outfit_replacement.dart';
import 'package:sewlect/features/outfit/presentation/state/saved_list_state.dart';

part 'saved_list_controller.g.dart';

@Riverpod(retry: noAutomaticRetry)
class SavedListController extends _$SavedListController
    with PagedLoading<Outfit> {
  bool _refreshing = false;
  bool _changedWhileLoading = false;

  @override
  Future<SavedListState> build(SavedSegment segment) async {
    restartPaging();
    _refreshing = false;
    _changedWhileLoading = false;
    listenToOutfitReplacements(ref, _apply);
    final page = await fetchPage(0);
    return SavedListState(
      outfits: firstPage(page),
      stale: _changedWhileLoading,
    );
  }

  @override
  Future<Paged<Outfit>> fetchPage(int pageIndex) {
    final repository = ref.read(savedOutfitsRepositoryProvider);
    return switch (segment) {
      SavedSegment.saved => repository.saved(
        pageIndex: pageIndex,
        size: PagingTuning.pageSize,
      ),
      SavedSegment.liked => repository.liked(
        pageIndex: pageIndex,
        size: PagingTuning.pageSize,
      ),
    };
  }

  @override
  PagedListState<Outfit>? get pagedList => state.value?.outfits;

  @override
  void writePagedList(PagedListState<Outfit> list) =>
      _update((latest) => latest.copyWith(outfits: list));

  @override
  bool get pagingMounted => ref.mounted;

  @override
  Object pagedKey(Outfit item) => item.outfitId;

  Future<void> refreshWhenShown() async {
    final current = state.value;
    if (current == null || !current.stale || _refreshing) {
      return;
    }
    _refreshing = true;
    state = AsyncData(current.copyWith(stale: false));
    try {
      final page = await fetchPage(0);
      if (!ref.mounted) {
        return;
      }
      restartPaging();
      state = AsyncData(
        SavedListState(
          outfits: firstPage(page),
          stale: state.value?.stale ?? false,
        ),
      );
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

  void _apply(OutfitReplacement replacement) {
    final next = replacement.next;
    if (replacement.previousId != next.outfitId) {
      return;
    }
    _changedWhileLoading = true;
    _update((latest) {
      final stale = latest.copyWith(stale: true);
      final list = latest.outfits;
      if (!list.items.any((outfit) => outfit.outfitId == next.outfitId)) {
        return stale;
      }
      if (_belongs(next)) {
        return stale.copyWith(
          outfits: list.copyWith(
            items: [
              for (final outfit in list.items)
                if (outfit.outfitId == next.outfitId) next else outfit,
            ],
          ),
        );
      }
      final outfits = [
        for (final outfit in list.items)
          if (outfit.outfitId != next.outfitId) outfit,
      ];
      final nextPage = list.nextPage;
      return stale.copyWith(
        outfits: list.copyWith(
          items: outfits,
          totalCount: math.max(0, list.totalCount - 1),
          nextPage: nextPage == null
              ? null
              : math.min(nextPage, outfits.length ~/ PagingTuning.pageSize),
        ),
      );
    });
  }

  bool _belongs(Outfit outfit) => switch (segment) {
    SavedSegment.saved => outfit.engagement.savedByViewer,
    SavedSegment.liked => outfit.engagement.likedByViewer,
  };

  void _update(SavedListState Function(SavedListState latest) change) {
    final latest = state.value;
    if (!ref.mounted || latest == null) {
      return;
    }
    state = AsyncData(change(latest));
  }
}
