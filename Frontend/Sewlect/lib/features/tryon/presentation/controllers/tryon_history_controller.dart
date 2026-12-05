import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/core/session/session_state.dart';
import 'package:sewlect/features/tryon/data/repositories/tryon_repository_provider.dart';
import 'package:sewlect/features/tryon/domain/models/tryon_summary.dart';
import 'package:sewlect/features/tryon/presentation/state/tryon_history_state.dart';

part 'tryon_history_controller.g.dart';

@Riverpod(keepAlive: true, retry: noAutomaticRetry)
class TryonHistoryController extends _$TryonHistoryController {
  int _generation = 0;
  final Set<int> _refetched = {};

  @override
  FutureOr<TryonHistoryState> build() {
    _generation++;
    _refetched.clear();
    return switch (ref.watch(sessionControllerProvider)) {
      SessionSignedIn() => _loadFirst(),
      SessionUnknown() || SessionSignedOut() => const TryonHistoryState(),
    };
  }

  Future<TryonHistoryState> _loadFirst() async {
    final page = await ref.watch(tryonRepositoryProvider).history(page: 0);
    return TryonHistoryState(pages: [page]);
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future.then<void>((_) {}, onError: (Object _) {});
  }

  Future<void> loadMore() async {
    if (state.value?.loadMoreFailure == null) {
      await _loadNext();
    }
  }

  Future<void> retryLoadMore() => _loadNext();

  Future<void> imageUnavailable(TryonSummary item) async {
    final current = state.value;
    if (current == null) {
      return;
    }
    final page = current.pages
        .where((page) => page.items.contains(item))
        .firstOrNull;
    if (page == null || !_refetched.add(page.pageIndex)) {
      return;
    }
    final generation = _generation;
    try {
      final fresh = await ref
          .read(tryonRepositoryProvider)
          .history(page: page.pageIndex);
      _update(
        generation,
        (latest) => latest.copyWith(
          pages: [
            for (final loaded in latest.pages)
              if (loaded.pageIndex == fresh.pageIndex) fresh else loaded,
          ],
        ),
      );
    } on AppFailure {
      return;
    }
  }

  Future<void> _loadNext() async {
    final current = state.value;
    final pageIndex = current?.nextPage;
    if (current == null || current.loadingMore || pageIndex == null) {
      return;
    }
    final generation = _generation;
    _update(
      generation,
      (latest) => latest.copyWith(loadingMore: true, loadMoreFailure: null),
    );
    try {
      final page = await ref
          .read(tryonRepositoryProvider)
          .history(page: pageIndex);
      _update(
        generation,
        (latest) =>
            latest.copyWith(pages: [...latest.pages, page], loadingMore: false),
      );
    } on AppFailure catch (error) {
      _update(
        generation,
        (latest) => latest.copyWith(loadingMore: false, loadMoreFailure: error),
      );
    }
  }

  void _update(
    int generation,
    TryonHistoryState Function(TryonHistoryState latest) change,
  ) {
    if (!ref.mounted || generation != _generation) {
      return;
    }
    if (state.value case final latest?) {
      state = AsyncData(change(latest));
    }
  }
}
