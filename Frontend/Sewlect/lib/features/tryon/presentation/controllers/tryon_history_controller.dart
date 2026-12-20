import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/paging/paged.dart';
import 'package:sewlect/core/paging/paged_list_state.dart';
import 'package:sewlect/core/paging/paged_loading.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/core/session/session_state.dart';
import 'package:sewlect/features/tryon/data/repositories/tryon_repository_provider.dart';
import 'package:sewlect/features/tryon/domain/models/tryon_summary.dart';

part 'tryon_history_controller.g.dart';

/// The person's try-ons, newest first. A page whose image links expired is
/// read again, once.
@Riverpod(keepAlive: true, retry: noAutomaticRetry)
class TryonHistoryController extends _$TryonHistoryController
    with PagedLoading<TryonSummary> {
  static const PagedListState<TryonSummary> _none = PagedListState(
    items: [],
    totalCount: 0,
  );

  /// The pages loaded so far, so one can be read again in its place.
  List<Paged<TryonSummary>> _pages = const [];
  final Set<int> _refetched = {};

  @override
  FutureOr<PagedListState<TryonSummary>> build() {
    restartPaging();
    _pages = const [];
    _refetched.clear();
    return switch (ref.watch(sessionControllerProvider)) {
      SessionSignedIn() => _loadFirst(),
      SessionUnknown() || SessionSignedOut() => _none,
    };
  }

  Future<PagedListState<TryonSummary>> _loadFirst() async {
    ref.watch(tryonRepositoryProvider);
    return firstPage(await fetchPage(0));
  }

  @override
  Future<Paged<TryonSummary>> fetchPage(int pageIndex) =>
      ref.read(tryonRepositoryProvider).history(page: pageIndex);

  @override
  PagedListState<TryonSummary>? get pagedList => state.value;

  @override
  void writePagedList(PagedListState<TryonSummary> list) {
    if (state.value != null) {
      state = AsyncData(list);
    }
  }

  @override
  bool get pagingMounted => ref.mounted;

  @override
  Object pagedKey(TryonSummary item) => item.id;

  @override
  List<TryonSummary> mergePage(
    List<TryonSummary> existing,
    Paged<TryonSummary> page,
  ) {
    _pages = [..._pages, page];
    return _items();
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future.then<void>((_) {}, onError: (Object _) {});
  }

  Future<void> imageUnavailable(TryonSummary item) async {
    final page = _pages.where((page) => page.items.contains(item)).firstOrNull;
    if (page == null || !_refetched.add(page.pageIndex)) {
      return;
    }
    try {
      final fresh = await fetchPage(page.pageIndex);
      final latest = state.value;
      final stillLoaded = _pages.any((loaded) => identical(loaded, page));
      if (!ref.mounted || latest == null || !stillLoaded) {
        return;
      }
      _pages = [
        for (final loaded in _pages)
          if (loaded.pageIndex == fresh.pageIndex) fresh else loaded,
      ];
      final last = _pages.last;
      state = AsyncData(
        latest.copyWith(
          items: _items(),
          totalCount: last.totalCount,
          nextPage: last.hasMore ? last.pageIndex + 1 : null,
        ),
      );
    } on AppFailure {
      return;
    }
  }

  /// Every loaded page in order, each item once.
  List<TryonSummary> _items() {
    final ids = <String>{};
    return [
      for (final page in _pages)
        for (final item in page.items)
          if (ids.add(item.id)) item,
    ];
  }
}
