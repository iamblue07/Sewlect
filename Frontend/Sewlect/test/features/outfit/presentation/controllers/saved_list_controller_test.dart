import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/paging/paged.dart';
import 'package:sewlect/core/paging/paged_list_state.dart';
import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect/features/outfit/presentation/controllers/saved_list_controller.dart';
import 'package:sewlect/features/outfit/presentation/state/saved_list_state.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_saved_outfits_repository.dart';
import '../../../../helpers/outfit_fixtures.dart';

void main() {
  late FakeSavedOutfitsRepository repository;
  late ProviderContainer container;

  SavedListController controller(SavedSegment segment) =>
      container.read(savedListControllerProvider(segment).notifier);

  SavedListState state([SavedSegment segment = SavedSegment.saved]) =>
      container.read(savedListControllerProvider(segment)).requireValue;

  PagedListState<Outfit> list([SavedSegment segment = SavedSegment.saved]) =>
      state(segment).outfits;

  List<String> ids([SavedSegment segment = SavedSegment.saved]) => [
    for (final outfit in list(segment).items) outfit.outfitId,
  ];

  Future<void> start(
    FakeSavedOutfitsRepository fake, {
    SavedSegment segment = SavedSegment.saved,
  }) async {
    repository = fake;
    container = await testContainer(saved: fake)
      ..listen(savedListControllerProvider(segment), (_, _) {});
    await container.read(savedListControllerProvider(segment).future);
  }

  void publish(Outfit next, {String? previousId}) => container
      .read(outfitReplacementsProvider.notifier)
      .replace(previousId ?? next.outfitId, next);

  Outfit engaged(Outfit outfit, {bool? saved, bool? liked}) => outfit.copyWith(
    engagement: outfit.engagement.copyWith(
      savedByViewer: saved ?? outfit.engagement.savedByViewer,
      likedByViewer: liked ?? outfit.engagement.likedByViewer,
    ),
  );

  group('loading', () {
    test('loads page 0 with twenty outfits and the total', () async {
      await start(FakeSavedOutfitsRepository.listing(saved: savedOutfits(24)));

      expect(repository.calls, ['saved:0:20']);
      expect(list().items, hasLength(20));
      expect(list().totalCount, 24);
      expect(list().nextPage, 1);
    });

    test('an empty list is empty', () async {
      await start(FakeSavedOutfitsRepository.listing());

      expect(list().isEmpty, isTrue);
    });

    test('a failure can be retried', () async {
      var fails = true;
      final fake = FakeSavedOutfitsRepository(
        savedHandler: (index, size) async {
          if (fails) {
            throw const AppFailure.network();
          }
          return FakeSavedOutfitsRepository.pageOf(
            savedOutfits(1),
            index,
            size,
          );
        },
      );
      container = await testContainer(saved: fake);
      final provider = savedListControllerProvider(SavedSegment.saved);
      container.listen(provider, (_, _) {});
      await expectLater(
        container.read(provider.future),
        throwsA(isA<NetworkFailure>()),
      );

      fails = false;
      container.invalidate(provider);
      await container.read(provider.future);

      expect(list().items, hasLength(1));
    });
  });

  group('paging', () {
    test('the next page is appended once', () async {
      await start(FakeSavedOutfitsRepository.listing(saved: savedOutfits(24)));

      final first = controller(SavedSegment.saved).loadMore();
      final second = controller(SavedSegment.saved).loadMore();
      await Future.wait([first, second]);

      expect(repository.calls, ['saved:0:20', 'saved:1:20']);
      expect(list().items, hasLength(24));
      expect(list().nextPage, isNull);
    });

    test('a duplicate id from a shifted page is dropped', () async {
      final all = savedOutfits(22);
      await start(
        FakeSavedOutfitsRepository(
          savedHandler: (index, size) async => Paged(
            items: index == 0 ? all.sublist(0, 20) : all.sublist(19),
            pageIndex: index,
            totalCount: 22,
            hasMore: index == 0,
          ),
        ),
      );

      await controller(SavedSegment.saved).loadMore();

      expect(ids(), [for (final outfit in all) outfit.outfitId]);
    });

    test('a failure keeps the tiles until a retry', () async {
      var fails = true;
      final all = savedOutfits(24);
      await start(
        FakeSavedOutfitsRepository(
          savedHandler: (index, size) async {
            if (index == 1 && fails) {
              throw const AppFailure.network();
            }
            return FakeSavedOutfitsRepository.pageOf(all, index, size);
          },
        ),
      );

      await controller(SavedSegment.saved).loadMore();
      expect(list().items, hasLength(20));
      expect(list().loadMoreFailure, isA<NetworkFailure>());

      await controller(SavedSegment.saved).loadMore();
      expect(repository.calls, hasLength(2));

      fails = false;
      await controller(SavedSegment.saved).retryLoadMore();
      expect(list().items, hasLength(24));
      expect(list().loadMoreFailure, isNull);
    });
  });

  group('events', () {
    test('an engagement change updates the tile and marks stale', () async {
      final all = savedOutfits(2);
      await start(FakeSavedOutfitsRepository.listing(saved: all));

      publish(engaged(all.first, liked: true));

      expect(list().items.first.engagement.likedByViewer, isTrue);
      expect(list().totalCount, 2);
      expect(state().stale, isTrue);
    });

    test('un-saving removes from Saved but not from Liked', () async {
      final all = savedOutfits(2, liked: true);
      await start(FakeSavedOutfitsRepository.listing(saved: all, liked: all));
      final liked = savedListControllerProvider(SavedSegment.liked);
      container.listen(liked, (_, _) {});
      await container.read(liked.future);

      publish(engaged(all.first, saved: false));

      expect(ids(), ['s1']);
      expect(list().totalCount, 1);
      expect(ids(SavedSegment.liked), ['s0', 's1']);
      expect(list(SavedSegment.liked).totalCount, 2);
    });

    test('un-liking removes from Liked but not from Saved', () async {
      final all = savedOutfits(2, liked: true);
      await start(FakeSavedOutfitsRepository.listing(saved: all, liked: all));
      final liked = savedListControllerProvider(SavedSegment.liked);
      container.listen(liked, (_, _) {});
      await container.read(liked.future);

      publish(engaged(all.first, liked: false));

      expect(ids(SavedSegment.liked), ['s1']);
      expect(ids(), ['s0', 's1']);
    });

    test('a removal rewinds the next page so nothing is skipped', () async {
      final all = savedOutfits(30);
      await start(FakeSavedOutfitsRepository.listing(saved: all));

      publish(engaged(all.first, saved: false));

      expect(list().nextPage, 0);
    });

    test('events are received while the listener is paused', () async {
      final all = savedOutfits(3);
      repository = FakeSavedOutfitsRepository.listing(saved: all);
      container = await testContainer(saved: repository);
      final provider = savedListControllerProvider(SavedSegment.saved);
      final subscription = container.listen(provider, (_, _) {});
      await container.read(provider.future);
      subscription.pause();

      publish(engaged(all[0], saved: false));
      publish(engaged(all[1], saved: false));
      subscription.resume();

      expect(ids(), ['s2']);
    });

    test('an edit replacement changes nothing', () async {
      final all = savedOutfits(2);
      await start(FakeSavedOutfitsRepository.listing(saved: all));
      final before = state();

      publish(testOutfit('edited'), previousId: 's0');

      expect(state(), before);
    });
  });

  group('refresh when shown', () {
    test('a fresh list sends nothing', () async {
      await start(FakeSavedOutfitsRepository.listing(saved: savedOutfits(1)));

      await controller(SavedSegment.saved).refreshWhenShown();

      expect(repository.calls, hasLength(1));
    });

    test('a stale list reloads page 0 and keeps tiles meanwhile', () async {
      final all = savedOutfits(2);
      await start(FakeSavedOutfitsRepository.listing(saved: all));
      final pending = Completer<Paged<Outfit>>();
      repository.savedHandler = (_, _) => pending.future;
      publish(testOutfit('new'));

      final refresh = controller(SavedSegment.saved).refreshWhenShown();

      expect(ids(), ['s0', 's1']);
      pending.complete(
        FakeSavedOutfitsRepository.pageOf(savedOutfits(3), 0, 20),
      );
      await refresh;
      expect(repository.calls, ['saved:0:20', 'saved:0:20']);
      expect(ids(), ['s0', 's1', 's2']);
      expect(state().stale, isFalse);
    });

    test('a failed quiet refresh keeps the tiles and toasts', () async {
      await start(FakeSavedOutfitsRepository.listing(saved: savedOutfits(2)));
      repository.savedHandler = (_, _) async =>
          throw const AppFailure.network();
      publish(testOutfit('new'));

      await controller(SavedSegment.saved).refreshWhenShown();

      expect(ids(), ['s0', 's1']);
      expect(state().stale, isTrue);
      expect(container.read(toastControllerProvider), hasLength(1));
    });
  });
}
