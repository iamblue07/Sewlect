import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/paging/paged_list_state.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/core/session/signed_out_reason.dart';
import 'package:sewlect/features/tryon/presentation/controllers/tryon_lookup.dart';
import 'package:sewlect/features/tryon/tryon.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_tryon.dart';

void main() {
  late FakeTryonRepository tryon;
  late ProviderContainer container;

  final first = testTryonPage(
    [testTryonSummary('a'), testTryonSummary('b')],
    totalCount: 3,
    hasMore: true,
  );
  final second = testTryonPage(
    [testTryonSummary('b'), testTryonSummary('c')],
    pageIndex: 1,
    totalCount: 3,
  );

  setUp(() {
    tryon = FakeTryonRepository()
      ..historyHandler = (page) async => page == 0 ? first : second;
  });

  Future<TryonHistoryController> open() async {
    container = await testContainer(tryon: tryon);
    await container
        .read(sessionControllerProvider.notifier)
        .establish(storedPair);
    container.listen(tryonHistoryControllerProvider, (_, _) {});
    await container.read(tryonHistoryControllerProvider.future);
    final controller = container.read(tryonHistoryControllerProvider.notifier);
    return controller;
  }

  PagedListState<TryonSummary> state() =>
      container.read(tryonHistoryControllerProvider).requireValue;

  List<String> ids() => [for (final item in state().items) item.id];

  test('loads the first page, then the next without duplicates', () async {
    final controller = await open();

    expect(ids(), ['a', 'b']);
    expect(state().totalCount, 3);

    await controller.loadMore();

    expect(ids(), ['a', 'b', 'c']);
    expect(state().nextPage, isNull);

    await controller.loadMore();

    expect(tryon.calls, ['history:0', 'history:1']);
  });

  test('a failed next page waits for a retry', () async {
    final controller = await open();
    tryon.historyHandler = (_) async => throw const AppFailure.network();

    await controller.loadMore();
    await controller.loadMore();

    expect(state().loadMoreFailure, const AppFailure.network());
    expect(tryon.countOf('history:1'), 1);

    tryon.historyHandler = (_) async => second;
    await controller.retryLoadMore();

    expect(ids(), ['a', 'b', 'c']);
  });

  test('refresh starts again from the first page', () async {
    final controller = await open();
    await controller.loadMore();

    await controller.refresh();

    expect(ids(), ['a', 'b']);
    expect(tryon.countOf('history:0'), 2);
  });

  test('an expired image refetches its page only once', () async {
    final controller = await open();

    await controller.imageUnavailable(state().items.first);
    await controller.imageUnavailable(state().items.last);

    expect(tryon.countOf('history:0'), 2);
  });

  test('nothing is kept after signing out', () async {
    await open();

    await container
        .read(sessionControllerProvider.notifier)
        .end(reason: SignedOutReason.signedOutByUser);
    await Future<void>.delayed(Duration.zero);

    expect(state().items, isEmpty);
  });

  test('the lookup finds a try-on on a later page', () async {
    await open();
    final provider = tryonLookupProvider('c');
    container.listen(provider, (_, _) {});

    expect((await container.read(provider.future))?.id, 'c');
  });

  test('the lookup gives up when there is nothing more', () async {
    await open();
    final provider = tryonLookupProvider('missing');
    container.listen(provider, (_, _) {});

    expect(await container.read(provider.future), isNull);
  });

  test('a try-on completed elsewhere reloads the history', () async {
    await open();
    tryon.submitHandler = (_, {required fresh}) async =>
        testTryonStatus(status: TryonRequestStatus.complete);
    final provider = tryonControllerProvider('o1');
    container.listen(provider, (_, _) {});

    await container.read(provider.notifier).start();
    await container.read(tryonHistoryControllerProvider.future);

    expect(tryon.countOf('history:0'), 2);
  });
}
