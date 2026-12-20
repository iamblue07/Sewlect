import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/paging/paged_list_state.dart';
import 'package:sewlect/features/stylist/domain/models/conversation_summary.dart';
import 'package:sewlect/features/stylist/presentation/controllers/stylist_deletions.dart';
import 'package:sewlect/features/stylist/presentation/controllers/stylist_history_controller.dart';
import 'package:sewlect/features/stylist/presentation/controllers/stylist_landing_provider.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_stylist_repository.dart';
import '../../../../helpers/stylist_fixtures.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  late FakeStylistRepository repository;
  late ProviderContainer container;

  StylistHistoryController controller() =>
      container.read(stylistHistoryControllerProvider.notifier);

  PagedListState<ConversationSummary> state() =>
      container.read(stylistHistoryControllerProvider).requireValue;

  List<String> ids() => [for (final item in state().items) item.id];

  setUp(() {
    repository = FakeStylistRepository(
      summaries: [for (var i = 0; i < 25; i++) testSummary(id: 'c$i')],
    );
  });

  Future<void> start() async {
    container = await testContainer(stylist: repository)
      ..listen(stylistHistoryControllerProvider, (_, _) {});
    await container.read(stylistHistoryControllerProvider.future);
  }

  test('loads twenty chats, then the next page', () async {
    await start();

    expect(ids(), hasLength(20));
    expect(state().nextPage, 1);

    await controller().loadMore();

    expect(ids(), hasLength(25));
    expect(state().nextPage, isNull);
    expect(repository.calls, ['history:0:20', 'history:1:20']);
  });

  test('a failed page waits for a retry', () async {
    await start();
    repository.historyHandler = (_, _) async =>
        throw const AppFailure.network();

    await controller().loadMore();
    await controller().loadMore();

    expect(state().loadMoreFailure, isNotNull);
    expect(repository.countOf('history:1:20'), 1);

    repository.historyHandler = null;
    await controller().retryLoadMore();

    expect(ids(), hasLength(25));
  });

  test('deleting removes the chat and remembers it', () async {
    await start();

    await controller().delete('c3');

    expect(ids(), isNot(contains('c3')));
    expect(container.read(stylistDeletionsProvider), {'c3'});
    expect(repository.countOf('delete:c3'), 1);
    expect(state().nextPage, 0);
  });

  test('a chat already gone stays removed', () async {
    await start();
    repository.deleteHandler = (_) async => throw const AppFailure.notFound();

    await controller().delete('c3');

    expect(ids(), isNot(contains('c3')));
    expect(container.read(toastControllerProvider), isEmpty);
  });

  test('a failed delete restores the chat where it was', () async {
    await start();
    repository.deleteHandler = (_) async => throw const AppFailure.network();

    await controller().delete('c3');

    expect(ids()[3], 'c3');
    expect(container.read(stylistDeletionsProvider), isEmpty);
    expect(container.read(toastControllerProvider), hasLength(1));
  });

  test('a chat still searching says so', () async {
    await start();
    repository.deleteHandler = (_) async => throw const AppFailure.conflict();

    await controller().delete('c3');

    expect(ids(), contains('c3'));
    expect(
      container.read(toastControllerProvider).single.message(testL10n),
      testL10n.stylistDeleteBusy,
    );
  });

  test('the landing resumes the latest open chat', () async {
    await start();
    container.listen(stylistLandingProvider, (_, _) {});

    expect(await container.read(stylistLandingProvider.future), 'c0');
  });

  test('a failed landing lookup shows the start screen', () async {
    repository.historyHandler = (_, _) async =>
        throw const AppFailure.network();
    container = await testContainer(stylist: repository)
      ..listen(stylistLandingProvider, (_, _) {});

    expect(await container.read(stylistLandingProvider.future), isNull);
  });
}
