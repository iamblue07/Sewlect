import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect/features/outfit/presentation/controllers/outfit_page_controller.dart';
import 'package:sewlect/features/outfit/presentation/state/outfit_page_state.dart';
import 'package:sewlect/features/outfit/presentation/state/quick_refinement.dart';
import 'package:sewlect/features/outfit/presentation/state/rail_refinement.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_interaction_repository.dart';
import '../../../../helpers/fake_outfit_repository.dart';
import '../../../../helpers/outfit_fixtures.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  late FakeOutfitRepository outfits;
  late FakeInteractionRepository interactions;
  late ProviderContainer container;
  late List<OutfitReplacement> published;
  late ProviderSubscription<AsyncValue<OutfitPageState>> pageSubscription;

  Future<void> start({Outfit? initial, String id = 'o1'}) async {
    outfits = FakeOutfitRepository();
    interactions = FakeInteractionRepository();
    container = await testContainer(
      outfits: outfits,
      interactions: interactions,
    );
    published = [];
    pageSubscription = container.listen(
      outfitPageControllerProvider(id, initial),
      (_, _) {},
    );
    container.listen(outfitReplacementsProvider, (_, next) {
      if (next != null) {
        published.add(next);
      }
    });
  }

  Future<void> settle() async {
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
  }

  OutfitPageController controller({Outfit? initial, String id = 'o1'}) =>
      container.read(outfitPageControllerProvider(id, initial).notifier);

  OutfitPageState state({Outfit? initial, String id = 'o1'}) =>
      container.read(outfitPageControllerProvider(id, initial)).requireValue;

  group('loading', () {
    test('with the outfit passed in, getOutfit is never called', () async {
      final initial = testOutfit('o1', roles: fourPieces);
      await start(initial: initial);

      await container.read(outfitPageControllerProvider('o1', initial).future);

      expect(state(initial: initial).outfit, initial);
      expect(state(initial: initial).railsLoaded, isFalse);
      expect(state(initial: initial).displayRails, hasLength(4));

      await settle();

      expect(outfits.calls, ['getRails:o1']);
      expect(state(initial: initial).railsLoaded, isTrue);
    });

    test('without it, the outfit loads first and then the rails', () async {
      await start();

      await container.read(outfitPageControllerProvider('o1', null).future);
      await settle();

      expect(outfits.calls, ['getOutfit:o1', 'getRails:o1']);
      expect(state().railsLoaded, isTrue);
    });

    test('a failed outfit load is an error', () async {
      await start();
      outfits.getOutfitHandler = (_) async => throw const AppFailure.network();

      container.invalidate(outfitPageControllerProvider('o1', null));

      await expectLater(
        container.read(outfitPageControllerProvider('o1', null).future),
        throwsA(const AppFailure.network()),
      );
    });

    test('a rails failure keeps the outfit and retry recovers', () async {
      final initial = testOutfit('o1', roles: fourPieces);
      await start(initial: initial);
      outfits.railsHandler = (_) async => throw const AppFailure.network();

      await container.read(outfitPageControllerProvider('o1', initial).future);
      await settle();

      expect(state(initial: initial).outfit, initial);
      expect(state(initial: initial).railsFailure, const AppFailure.network());
      expect(state(initial: initial).railsLoaded, isFalse);

      outfits.railsHandler = null;
      await controller(initial: initial).retryRails();

      expect(state(initial: initial).railsFailure, isNull);
      expect(state(initial: initial).railsLoaded, isTrue);
    });
  });

  group('editing', () {
    late Outfit initial;

    setUp(() async {
      initial = testOutfit('o1', roles: fourPieces);
      await start(initial: initial);
      await container.read(outfitPageControllerProvider('o1', initial).future);
      await settle();
    });

    test('a swap is busy, returns the new outfit and publishes it', () async {
      final answer = Completer<Outfit>();
      outfits.swapHandler = (_, _, _) => answer.future;

      final call = controller(initial: initial).swap('item-1', 'p9');

      expect(state(initial: initial).editing, isTrue);

      final next = testOutfit('o2');
      answer.complete(next);

      expect(await call, next);
      expect(state(initial: initial).editing, isFalse);
      expect(outfits.calls.last, 'swap:o1:item-1:p9');
      expect(published.single.previousId, 'o1');
      expect(published.single.next, next);
    });

    test('an add and a remove call the repository and publish', () async {
      final added = await controller(initial: initial)
          .add(GarmentRole.accessory, 'p9');
      final removed = await controller(initial: initial).remove('item-2');

      expect(added?.outfitId, 'o1-added');
      expect(removed?.outfitId, 'o1-removed');
      expect(outfits.calls, containsAll(['add:o1:accessory:p9']));
      expect(outfits.calls.last, 'remove:o1:item-2');
      expect(published, hasLength(2));
    });

    test('a failure returns null, frees the busy state and toasts', () async {
      outfits.swapHandler = (_, _, _) async =>
          throw const AppFailure.upstream(correlationId: 'corr-1');

      final result = await controller(initial: initial).swap('item-1', 'p9');

      expect(result, isNull);
      expect(state(initial: initial).editing, isFalse);
      expect(published, isEmpty);
      expect(container.read(toastControllerProvider), hasLength(1));
    });

    test('a second edit while one runs is ignored', () async {
      final answer = Completer<Outfit>();
      outfits.swapHandler = (_, _, _) => answer.future;

      final first = controller(initial: initial).swap('item-1', 'p9');
      final second = await controller(initial: initial).remove('item-2');

      expect(second, isNull);
      expect(outfits.calls.where((call) => call.startsWith('remove')), isEmpty);

      answer.complete(testOutfit('o2'));
      await first;
    });
  });

  group('see more', () {
    late Outfit initial;

    setUp(() async {
      initial = testOutfit('o1', roles: fourPieces);
      await start(initial: initial);
      outfits.railsHandler = (_) async => testRails(
        'o1',
        roles: [GarmentRole.top, GarmentRole.bottom, GarmentRole.footwear],
        emptyRoles: [GarmentRole.outerwear],
      );
      await container.read(outfitPageControllerProvider('o1', initial).future);
      await settle();
    });

    test('a filled rail loads its item alternatives once', () async {
      await controller(initial: initial).seeMore(GarmentRole.top);
      await controller(initial: initial).seeMore(GarmentRole.top);

      final top = state(initial: initial).rails!
          .firstWhere((rail) => rail.role == GarmentRole.top);
      expect(top.alternatives, hasLength(20));
      expect(state(initial: initial).expanded, {GarmentRole.top});
      expect(state(initial: initial).loadingMore, isEmpty);
      expect(
        outfits.calls.where((call) => call.startsWith('itemAlternatives')),
        ['itemAlternatives:o1:o1-top-item'],
      );
    });

    test('an empty rail loads the slot alternatives', () async {
      await controller(initial: initial).seeMore(GarmentRole.outerwear);

      expect(outfits.calls.last, 'slotAlternatives:o1:outerwear');
    });

    test('a failure frees the rail and toasts', () async {
      outfits.itemAlternativesHandler = (_, _) async =>
          throw const AppFailure.network();

      await controller(initial: initial).seeMore(GarmentRole.top);

      expect(state(initial: initial).loadingMore, isEmpty);
      expect(state(initial: initial).expanded, isEmpty);
      expect(container.read(toastControllerProvider), hasLength(1));
    });
  });

  group('AI menu and refine', () {
    late Outfit initial;

    Rail topRail({required List<Alternative> alternatives}) => Rail(
      role: GarmentRole.top,
      removable: false,
      itemId: 'o1-top-item',
      current: testItem(GarmentRole.top, prefix: 'o1'),
      alternatives: alternatives,
    );

    Alternative priced(String id, double price) => Alternative(
      productId: id,
      basePrice: price,
      productName: 'Alternative $id',
    );

    setUp(() async {
      initial = testOutfit('o1', roles: fourPieces);
      await start(initial: initial);
      outfits.railsHandler = (_) async => testRails(
        'o1',
        roles: [GarmentRole.top, GarmentRole.bottom, GarmentRole.footwear],
        emptyRoles: [GarmentRole.outerwear],
      );
      await container.read(outfitPageControllerProvider('o1', initial).future);
      await settle();
    });

    Rail railOf(GarmentRole role) =>
        state(initial: initial).rails!.firstWhere((rail) => rail.role == role);

    List<String> idsOf(GarmentRole role) =>
        state(initial: initial).refinements[role]!.alternatives
            .map((alt) => alt.productId)
            .toList();

    String toastText() =>
        container.read(toastControllerProvider).single.message(testL10n);

    group('the menu', () {
      test('opening one closes the other', () {
        final page = controller(initial: initial)..openMenu(GarmentRole.top);
        expect(state(initial: initial).menuRole, GarmentRole.top);

        page.openMenu(GarmentRole.bottom);
        expect(state(initial: initial).menuRole, GarmentRole.bottom);
      });

      test('closing another rail leaves the open one alone', () {
        final page = controller(initial: initial)
          ..openMenu(GarmentRole.bottom)
          ..closeMenu(GarmentRole.top);
        expect(state(initial: initial).menuRole, GarmentRole.bottom);

        page.closeMenu(GarmentRole.bottom);
        expect(state(initial: initial).menuRole, isNull);
      });
    });

    group('a chip', () {
      test('is loading, then replaces only that rail', () async {
        final answer = Completer<List<Alternative>>();
        outfits.refineHandler = (_, _, _) => answer.future;

        final call = controller(initial: initial)
            .refineWithQuick(GarmentRole.top, QuickRefinement.darker);

        final loading = state(initial: initial).refinements[GarmentRole.top]!;
        expect(loading.loading, isTrue);
        expect(loading.alternatives, isEmpty);
        expect(state(initial: initial).refinements.keys, [GarmentRole.top]);

        answer.complete(testAlternatives(3, prefix: 'dark'));
        await call;

        final done = state(initial: initial).refinements[GarmentRole.top]!;
        expect(done.loading, isFalse);
        expect(idsOf(GarmentRole.top), ['dark-0', 'dark-1', 'dark-2']);
        expect(
          done.source,
          const RefinementSource.quick(refinement: QuickRefinement.darker),
        );
        expect(railOf(GarmentRole.top).alternatives, hasLength(8));
        expect(railOf(GarmentRole.bottom).alternatives, hasLength(8));
        expect(
          outfits.calls.last,
          'refine:o1:o1-top-item:darker than: Piece top',
        );
      });

      test('on an empty slot refines the slot', () async {
        await controller(initial: initial)
            .refineWithQuick(GarmentRole.outerwear, QuickRefinement.darker);

        expect(
          outfits.calls.last,
          'refineEmptySlot:o1:outerwear:a dark outerwear piece',
        );
        expect(idsOf(GarmentRole.outerwear), hasLength(6));
      });
    });

    test('a description is trimmed and becomes the label', () async {
      await controller(initial: initial).refineWithDescription(
        GarmentRole.top,
        RefinePrompt('  something in navy \n'),
      );

      expect(
        state(initial: initial).refinements[GarmentRole.top]!.source,
        const RefinementSource.described(text: 'something in navy'),
      );
      expect(outfits.calls.last, 'refine:o1:o1-top-item:something in navy');
      expect(idsOf(GarmentRole.top), hasLength(6));
    });

    group('Cheaper', () {
      test('sends nothing and keeps cheaper pieces, ascending', () async {
        outfits.railsHandler = (_) async => OutfitRails(
          outfitId: 'o1',
          rails: [
            topRail(
              alternatives: [
                priced('a', 50),
                priced('b', 35),
                priced('c', 45),
                priced('d', 20),
                priced('e', 40),
              ],
            ),
          ],
        );
        container.invalidate(outfitPageControllerProvider('o1', initial));
        await container.read(
          outfitPageControllerProvider('o1', initial).future,
        );
        await settle();
        outfits.calls.clear();

        await controller(initial: initial)
            .refineWithQuick(GarmentRole.top, QuickRefinement.cheaper);

        expect(outfits.calls, isEmpty);
        expect(idsOf(GarmentRole.top), ['d', 'b']);
        expect(
          state(initial: initial).refinements[GarmentRole.top]!.loading,
          isFalse,
        );
      });

      test('on an empty slot keeps every piece, ascending', () async {
        await controller(initial: initial)
            .refineWithQuick(GarmentRole.outerwear, QuickRefinement.cheaper);

        final prices = state(initial: initial)
            .refinements[GarmentRole.outerwear]!
            .alternatives
            .map((alt) => alt.basePrice)
            .toList();
        expect(prices, hasLength(8));
        expect(prices, [...prices]..sort());
      });

      test('with nothing cheaper the refinement is empty', () async {
        outfits.railsHandler = (_) async => OutfitRails(
          outfitId: 'o1',
          rails: [
            topRail(alternatives: [priced('a', 90), priced('b', 40)]),
          ],
        );
        container.invalidate(outfitPageControllerProvider('o1', initial));
        await container.read(
          outfitPageControllerProvider('o1', initial).future,
        );
        await settle();

        await controller(initial: initial)
            .refineWithQuick(GarmentRole.top, QuickRefinement.cheaper);

        final refinement = state(initial: initial)
            .refinements[GarmentRole.top]!;
        expect(refinement.alternatives, isEmpty);
        expect(refinement.loading, isFalse);
      });

      test('starts from the "See more" list when it is expanded', () async {
        final page = controller(initial: initial);
        await page.seeMore(GarmentRole.top);
        await page.refineWithQuick(GarmentRole.top, QuickRefinement.cheaper);

        final ids = idsOf(GarmentRole.top);
        expect(ids, hasLength(10));
        expect(ids.first, 'more-0');
        expect(ids.every((id) => id.startsWith('more-')), isTrue);
      });
    });

    test('clearing restores the original alternatives', () async {
      final page = controller(initial: initial);
      await page.refineWithQuick(GarmentRole.top, QuickRefinement.darker);
      final original = railOf(GarmentRole.top).alternatives;

      page.clearRefinement(GarmentRole.top);

      expect(state(initial: initial).refinements, isEmpty);
      expect(railOf(GarmentRole.top).alternatives, original);
    });

    test(
      'a new refinement replaces the old and starts from the originals',
      () async {
        final page = controller(initial: initial);
        await page.refineWithQuick(GarmentRole.top, QuickRefinement.darker);

        await page.refineWithQuick(GarmentRole.top, QuickRefinement.cheaper);

        final refinement = state(initial: initial)
            .refinements[GarmentRole.top]!;
        expect(
          refinement.source,
          const RefinementSource.quick(refinement: QuickRefinement.cheaper),
        );
        expect(
          idsOf(GarmentRole.top).every((id) => id.startsWith('o1-top-')),
          isTrue,
        );
        expect(
          outfits.calls.where((call) => call.startsWith('refine:')),
          hasLength(1),
        );
      },
    );

    group('failures', () {
      test('keep the previous alternatives and toast', () async {
        final page = controller(initial: initial);
        await page.refineWithQuick(GarmentRole.top, QuickRefinement.darker);
        final before = state(initial: initial).refinements[GarmentRole.top];
        outfits.refineHandler = (_, _, _) async =>
            throw const AppFailure.upstream(correlationId: 'corr-1');

        await page.refineWithQuick(GarmentRole.top, QuickRefinement.lighter);

        expect(state(initial: initial).refinements[GarmentRole.top], before);
        expect(toastText(), testL10n.outfitRefineFailed);
      });

      test('with nothing before leave the rail unrefined', () async {
        outfits.refineHandler = (_, _, _) async =>
            throw const AppFailure.network();

        await controller(initial: initial)
            .refineWithQuick(GarmentRole.top, QuickRefinement.darker);

        expect(state(initial: initial).refinements, isEmpty);
        expect(toastText(), testL10n.outfitRefineFailed);
      });

      test('a 429 shows the try-again toast and nothing retries', () async {
        outfits.refineHandler = (_, _, _) async =>
            throw const AppFailure.rateLimited();

        await controller(initial: initial)
            .refineWithQuick(GarmentRole.top, QuickRefinement.darker);

        expect(state(initial: initial).refinements, isEmpty);
        expect(toastText(), testL10n.failureRateLimited);
        expect(
          outfits.calls.where((call) => call.startsWith('refine:')),
          hasLength(1),
        );
      });
    });

    group('a late result', () {
      late Completer<List<Alternative>> answer;

      setUp(() {
        answer = Completer<List<Alternative>>();
        outfits.refineHandler = (_, _, _) => answer.future;
      });

      test('after a clear is dropped', () async {
        final page = controller(initial: initial);
        final call = page.refineWithQuick(
          GarmentRole.top,
          QuickRefinement.darker,
        );

        page.clearRefinement(GarmentRole.top);
        answer.complete(testAlternatives(3, prefix: 'late'));
        await call;

        expect(state(initial: initial).refinements, isEmpty);
      });

      test('after a replacement is dropped', () async {
        final page = controller(initial: initial);
        final call = page.refineWithQuick(
          GarmentRole.top,
          QuickRefinement.darker,
        );

        await page.refineWithQuick(GarmentRole.top, QuickRefinement.cheaper);
        answer.complete(testAlternatives(3, prefix: 'late'));
        await call;

        expect(
          state(initial: initial).refinements[GarmentRole.top]!.source,
          const RefinementSource.quick(refinement: QuickRefinement.cheaper),
        );
      });

      test('a late failure after a clear shows no toast', () async {
        final page = controller(initial: initial);
        final call = page.refineWithQuick(
          GarmentRole.top,
          QuickRefinement.darker,
        );

        page.clearRefinement(GarmentRole.top);
        answer.completeError(const AppFailure.network());
        await call;

        expect(container.read(toastControllerProvider), isEmpty);
      });

      test('after the page is gone is dropped', () async {
        final call = controller(initial: initial)
            .refineWithQuick(GarmentRole.top, QuickRefinement.darker);

        pageSubscription.close();
        await settle();
        answer.complete(testAlternatives(3, prefix: 'late'));

        await expectLater(call, completes);
        expect(container.read(toastControllerProvider), isEmpty);
      });
    });

    test('a refine in flight does not block an edit', () async {
      outfits.refineHandler = (_, _, _) =>
          Completer<List<Alternative>>().future;
      final page = controller(initial: initial);
      unawaited(page.refineWithQuick(GarmentRole.top, QuickRefinement.darker));

      final next = await page.swap('item-1', 'p9');

      expect(next?.outfitId, 'o1-swapped');
      expect(published.single.next, next);
    });
  });

  group('like and save', () {
    test('a like updates the page and publishes the outfit', () async {
      final initial = testOutfit('o1', roles: fourPieces);
      await start(initial: initial);
      await container.read(outfitPageControllerProvider('o1', initial).future);

      await controller(initial: initial).toggleLike();

      expect(state(initial: initial).outfit.engagement.likedByViewer, isTrue);
      expect(state(initial: initial).outfit.engagement.likeCount, 13);
      expect(interactions.calls, [('o1', 'like', true)]);
      expect(published, isNotEmpty);
      expect(published.last.previousId, 'o1');
      expect(published.last.next.engagement.likedByViewer, isTrue);
    });

    test('a save updates the page', () async {
      final initial = testOutfit('o1', roles: fourPieces);
      await start(initial: initial);
      await container.read(outfitPageControllerProvider('o1', initial).future);

      await controller(initial: initial).toggleSave();

      expect(state(initial: initial).outfit.engagement.savedByViewer, isTrue);
      expect(interactions.calls, [('o1', 'save', true)]);
    });
  });
}
