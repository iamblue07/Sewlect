import 'dart:math' as math;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/feedback/toast_tone.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';
import 'package:sewlect/features/stylist/data/repositories/stylist_repository_provider.dart';
import 'package:sewlect/features/stylist/domain/models/conversation_summary.dart';
import 'package:sewlect/features/stylist/presentation/controllers/stylist_deletions.dart';
import 'package:sewlect/features/stylist/presentation/state/stylist_history_state.dart';
import 'package:sewlect/features/stylist/presentation/state/stylist_tuning.dart';

part 'stylist_history_controller.g.dart';

@Riverpod(retry: noAutomaticRetry)
class StylistHistoryController extends _$StylistHistoryController {
  @override
  Future<StylistHistoryState> build() async {
    final page = await ref
        .watch(stylistRepositoryProvider)
        .history(pageIndex: 0, size: StylistTuning.pageSize);
    return StylistHistoryState(
      items: page.items,
      nextPage: page.hasMore ? 1 : null,
    );
  }

  Future<void> loadMore() async {
    if (state.value?.loadMoreFailure == null) {
      await _loadNext();
    }
  }

  Future<void> retryLoadMore() => _loadNext();

  Future<void> delete(String conversationId) async {
    final current = state.value;
    if (current == null) {
      return;
    }
    final index = current.items.indexWhere((item) => item.id == conversationId);
    if (index < 0) {
      return;
    }
    final removed = current.items[index];
    final repository = ref.read(stylistRepositoryProvider);
    final deletions = ref.read(stylistDeletionsProvider.notifier);
    final toasts = ref.read(toastControllerProvider.notifier);
    _update((latest) {
      final items = [
        for (final item in latest.items)
          if (item.id != conversationId) item,
      ];
      final nextPage = latest.nextPage;
      return latest.copyWith(
        items: items,
        nextPage: nextPage == null
            ? null
            : math.min(nextPage, items.length ~/ StylistTuning.pageSize),
      );
    });
    deletions.add(conversationId);
    try {
      await repository.delete(conversationId);
    } on NotFoundFailure {
      return;
    } on AppFailure catch (error) {
      deletions.remove(conversationId);
      _restore(removed, index);
      if (error is ConflictFailure) {
        toasts.show((l10n) => l10n.stylistDeleteBusy, tone: ToastTone.error);
      } else {
        toasts.showFailure(error);
      }
    }
  }

  void _restore(ConversationSummary removed, int index) {
    _update((latest) {
      if (latest.items.any((item) => item.id == removed.id)) {
        return latest;
      }
      return latest.copyWith(
        items: [...latest.items]
          ..insert(math.min(index, latest.items.length), removed),
      );
    });
  }

  Future<void> _loadNext() async {
    final current = state.value;
    final pageIndex = current?.nextPage;
    if (current == null || current.loadingMore || pageIndex == null) {
      return;
    }
    _update(
      (latest) => latest.copyWith(loadingMore: true, loadMoreFailure: null),
    );
    try {
      final page = await ref
          .read(stylistRepositoryProvider)
          .history(pageIndex: pageIndex, size: StylistTuning.pageSize);
      _update((latest) {
        final ids = {for (final item in latest.items) item.id};
        return latest.copyWith(
          items: [
            ...latest.items,
            for (final item in page.items)
              if (ids.add(item.id)) item,
          ],
          nextPage: page.hasMore ? pageIndex + 1 : null,
          loadingMore: false,
        );
      });
    } on AppFailure catch (error) {
      _update(
        (latest) => latest.copyWith(loadingMore: false, loadMoreFailure: error),
      );
    }
  }

  void _update(
    StylistHistoryState Function(StylistHistoryState latest) change,
  ) {
    if (!ref.mounted) {
      return;
    }
    final latest = state.value;
    if (latest != null) {
      state = AsyncData(change(latest));
    }
  }
}
