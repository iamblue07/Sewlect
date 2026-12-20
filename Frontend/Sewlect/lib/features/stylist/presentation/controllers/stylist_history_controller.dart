import 'dart:math' as math;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/feedback/toast_tone.dart';
import 'package:sewlect/core/paging/paged.dart';
import 'package:sewlect/core/paging/paged_list_state.dart';
import 'package:sewlect/core/paging/paged_loading.dart';
import 'package:sewlect/core/paging/paging_tuning.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';
import 'package:sewlect/features/stylist/data/repositories/stylist_repository_provider.dart';
import 'package:sewlect/features/stylist/domain/models/conversation_summary.dart';
import 'package:sewlect/features/stylist/presentation/controllers/stylist_deletions.dart';

part 'stylist_history_controller.g.dart';

@Riverpod(retry: noAutomaticRetry)
class StylistHistoryController extends _$StylistHistoryController
    with PagedLoading<ConversationSummary> {
  @override
  Future<PagedListState<ConversationSummary>> build() async {
    restartPaging();
    ref.watch(stylistRepositoryProvider);
    return firstPage(await fetchPage(0));
  }

  @override
  Future<Paged<ConversationSummary>> fetchPage(int pageIndex) => ref
      .read(stylistRepositoryProvider)
      .history(pageIndex: pageIndex, size: PagingTuning.pageSize);

  @override
  PagedListState<ConversationSummary>? get pagedList => state.value;

  @override
  void writePagedList(PagedListState<ConversationSummary> list) =>
      _update((_) => list);

  @override
  bool get pagingMounted => ref.mounted;

  @override
  Object pagedKey(ConversationSummary item) => item.id;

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
            : math.min(nextPage, items.length ~/ PagingTuning.pageSize),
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

  void _update(
    PagedListState<ConversationSummary> Function(
      PagedListState<ConversationSummary> latest,
    )
    change,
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
