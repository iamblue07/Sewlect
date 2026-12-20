import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/paging/paged.dart';
import 'package:sewlect/core/paging/paged_list_state.dart';
import 'package:sewlect/core/paging/paged_loading.dart';

/// A notifier stand-in: its state is the list, and each fetch waits for the
/// test to answer it.
final class _FakeList with PagedLoading<int> {
  PagedListState<int>? list;
  bool mounted = true;
  final List<int> asked = [];
  final List<Completer<Paged<int>>> pending = [];
  final List<AppFailure> failures = [];

  @override
  Future<Paged<int>> fetchPage(int pageIndex) {
    asked.add(pageIndex);
    final answer = Completer<Paged<int>>();
    pending.add(answer);
    return answer.future;
  }

  @override
  PagedListState<int>? get pagedList => list;

  @override
  void writePagedList(PagedListState<int> list) => this.list = list;

  @override
  bool get pagingMounted => mounted;

  @override
  Object pagedKey(int item) => item;

  @override
  void onLoadMoreFailed(AppFailure failure) => failures.add(failure);

  /// Starts the list from a first page of [items].
  void start(List<int> items, {bool hasMore = true, int totalCount = 6}) {
    restartPaging();
    list = firstPage(
      Paged(
        items: items,
        pageIndex: 0,
        totalCount: totalCount,
        hasMore: hasMore,
      ),
    );
  }

  /// Answers the oldest fetch still out.
  void answer(
    List<int> items, {
    required int pageIndex,
    bool hasMore = false,
  }) => pending
      .removeAt(0)
      .complete(
        Paged(
          items: items,
          pageIndex: pageIndex,
          totalCount: 6,
          hasMore: hasMore,
        ),
      );

  void fail(AppFailure failure) => pending.removeAt(0).completeError(failure);
}

void main() {
  late _FakeList fake;

  setUp(() => fake = _FakeList()..start([1, 2]));

  test('the first page sets the items, the total and the next page', () {
    expect(fake.list!.items, [1, 2]);
    expect(fake.list!.totalCount, 6);
    expect(fake.list!.nextPage, 1);
  });

  test('loads the next page and adds what it has not seen', () async {
    final load = fake.loadMore();
    expect(fake.list!.loadingMore, isTrue);

    fake.answer([2, 3, 4], pageIndex: 1, hasMore: true);
    await load;

    expect(fake.asked, [1]);
    expect(fake.list!.items, [1, 2, 3, 4]);
    expect(fake.list!.nextPage, 2);
    expect(fake.list!.loadingMore, isFalse);
  });

  test('a load while one is out asks for nothing', () async {
    final first = fake.loadMore();
    final second = fake.loadMore();
    final retry = fake.retryLoadMore();

    expect(fake.asked, [1]);
    fake.answer([3], pageIndex: 1, hasMore: true);
    await Future.wait([first, second, retry]);

    expect(fake.list!.items, [1, 2, 3]);
  });

  test('a failure waits for a retry, which loads the page', () async {
    final load = fake.loadMore();
    fake.fail(const AppFailure.network());
    await load;

    expect(fake.list!.loadMoreFailure, isA<NetworkFailure>());
    expect(fake.list!.loadingMore, isFalse);
    expect(fake.failures, [isA<NetworkFailure>()]);

    await fake.loadMore();
    expect(fake.asked, [1]);

    final retry = fake.retryLoadMore();
    expect(fake.list!.loadMoreFailure, isNull);
    fake.answer([3], pageIndex: 1);
    await retry;

    expect(fake.asked, [1, 1]);
    expect(fake.list!.items, [1, 2, 3]);
    expect(fake.list!.loadMoreFailure, isNull);
  });

  test('the end of the list asks for nothing more', () async {
    final load = fake.loadMore();
    fake.answer([3, 4], pageIndex: 1);
    await load;

    expect(fake.list!.nextPage, isNull);
    expect(fake.list!.hasMore, isFalse);

    await fake.loadMore();
    await fake.retryLoadMore();

    expect(fake.asked, [1]);
  });

  test('an answer from before the list started over is dropped', () async {
    final load = fake.loadMore();
    fake
      ..start([7, 8])
      ..answer([3, 4], pageIndex: 1);
    await load;

    expect(fake.list!.items, [7, 8]);
    expect(fake.list!.nextPage, 1);
  });

  test('a failure from before the list started over is dropped', () async {
    final load = fake.loadMore();
    fake
      ..start([7, 8])
      ..fail(const AppFailure.network());
    await load;

    expect(fake.list!.loadMoreFailure, isNull);
    expect(fake.failures, isEmpty);
  });

  test('nothing is written once the notifier is gone', () async {
    final load = fake.loadMore();
    fake
      ..mounted = false
      ..answer([3], pageIndex: 1);
    await load;

    expect(fake.list!.items, [1, 2]);
  });
}
