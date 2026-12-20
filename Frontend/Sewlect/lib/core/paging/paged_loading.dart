import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/paging/paged.dart';
import 'package:sewlect/core/paging/paged_list_state.dart';

/// Loads the next pages of a list for a notifier whose state holds a
/// [PagedListState].
///
/// One page loads at a time. An answer that arrives after the list started
/// over, through [restartPaging], is dropped.
mixin PagedLoading<T> {
  int _generation = 0;

  /// The page at [pageIndex], the first being 0.
  Future<Paged<T>> fetchPage(int pageIndex);

  /// The list in the state, or null while there is none.
  PagedListState<T>? get pagedList;

  /// Puts [list] in the state, keeping the rest of it.
  void writePagedList(PagedListState<T> list);

  /// Whether the notifier still takes answers.
  bool get pagingMounted;

  /// What tells two items apart, so a page that overlaps the last one adds
  /// nothing twice.
  Object pagedKey(T item);

  /// The items once [page] is added to [existing].
  List<T> mergePage(List<T> existing, Paged<T> page) {
    final keys = {for (final item in existing) pagedKey(item)};
    return [
      ...existing,
      for (final item in page.items)
        if (keys.add(pagedKey(item))) item,
    ];
  }

  /// The page to load after [page], once its items made [merged].
  int? nextPageAfter(Paged<T> page, List<T> merged) =>
      page.hasMore ? page.pageIndex + 1 : null;

  /// Called once a failed load is in the state.
  void onLoadMoreFailed(AppFailure failure) {}

  /// Drops the answers to every load still out. Called when the list starts
  /// over, before its first page is asked for.
  void restartPaging() => _generation++;

  /// The list holding only its first page.
  PagedListState<T> firstPage(Paged<T> page) {
    final items = mergePage(const [], page);
    return PagedListState(
      items: items,
      totalCount: page.totalCount,
      nextPage: nextPageAfter(page, items),
    );
  }

  /// Loads the next page when the list asks for it, such as near its end.
  /// Does nothing while a failed load is shown.
  Future<void> loadMore() async {
    if (pagedList?.loadMoreFailure == null) {
      await _loadNext();
    }
  }

  /// Loads the next page when the person asks for it, also after a failure.
  Future<void> retryLoadMore() => _loadNext();

  Future<void> _loadNext() async {
    final current = pagedList;
    final pageIndex = current?.nextPage;
    if (current == null || current.loadingMore || pageIndex == null) {
      return;
    }
    final generation = _generation;
    writePagedList(current.copyWith(loadingMore: true, loadMoreFailure: null));
    try {
      final page = await fetchPage(pageIndex);
      _write(generation, (latest) {
        final items = mergePage(latest.items, page);
        return latest.copyWith(
          items: items,
          totalCount: page.totalCount,
          nextPage: nextPageAfter(page, items),
          loadingMore: false,
        );
      });
    } on AppFailure catch (failure) {
      final written = _write(
        generation,
        (latest) =>
            latest.copyWith(loadingMore: false, loadMoreFailure: failure),
      );
      if (written) {
        onLoadMoreFailed(failure);
      }
    }
  }

  bool _write(
    int generation,
    PagedListState<T> Function(PagedListState<T> latest) change,
  ) {
    final latest = pagedList;
    if (!pagingMounted || generation != _generation || latest == null) {
      return false;
    }
    writePagedList(change(latest));
    return true;
  }
}
