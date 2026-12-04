import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/feed/domain/models/feed_batch.dart';
import 'package:sewlect/features/feed/presentation/controllers/feed_controller.dart';
import 'package:sewlect/features/feed/presentation/state/feed_state.dart';
import 'package:sewlect/features/feed/presentation/state/grid_variant.dart';
import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect/features/social/social.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_feed_repository.dart';
import '../../../../helpers/fake_interaction_repository.dart';
import '../../../../helpers/outfit_fixtures.dart';

void main() {
  late FakeFeedRepository feed;
  late FakeInteractionRepository interactions;
  late ProviderContainer container;

  Future<void> start(FakeFeedRepository repository) async {
    feed = repository;
    interactions = FakeInteractionRepository();
    container = await testContainer(feed: feed, interactions: interactions)
      ..listen(feedControllerProvider, (_, _) {});
    await container.read(feedControllerProvider.future);
  }

  FeedController controller() =>
      container.read(feedControllerProvider.notifier);

  FeedState state() => container.read(feedControllerProvider).requireValue;

  Engagement engagementOf(String outfitId) => state().entries
      .firstWhere((entry) => entry.outfit.outfitId == outfitId)
      .outfit
      .engagement;

  List<String> ids() => [
    for (final entry in state().entries) entry.outfit.outfitId,
  ];

  test('a toggle publishes the engagement change', () async {
    await start(
      FakeFeedRepository.paged([
        [testFeedItem('a')],
      ]),
    );
    final published = <OutfitReplacement>[];
    container.listen(outfitReplacementsProvider, (_, next) {
      if (next != null) {
        published.add(next);
      }
    });

    await controller().toggleSave('a');

    expect(published, isNotEmpty);
    expect(published.last.previousId, 'a');
    expect(published.last.next.outfitId, 'a');
    expect(published.last.next.engagement.savedByViewer, isTrue);
  });

  group('paging', () {
    test('loads the first page on build', () async {
      await start(
        FakeFeedRepository.paged([
          [testFeedItem('a'), testFeedItem('b')],
          [testFeedItem('c')],
        ]),
      );

      expect(state().entries, hasLength(2));
      expect(state().nextCursor, 'page-1');
      expect(state().reachedEnd, isFalse);
      expect(feed.cursors, [null]);
    });

    test('load more appends the next page with its cursor', () async {
      await start(
        FakeFeedRepository.paged([
          [testFeedItem('a')],
          [testFeedItem('b'), testFeedItem('c')],
        ]),
      );

      await controller().loadMore();

      expect(feed.cursors, [null, 'page-1']);
      expect(ids(), ['a', 'b', 'c']);
      expect(state().reachedEnd, isTrue);
      expect(state().loadingMore, isFalse);
    });

    test('only one load more runs at a time', () async {
      final pending = Completer<FeedBatch>();
      await start(
        FakeFeedRepository(
          (cursor) => cursor == null
              ? Future.value(
                  FeedBatch(items: [testFeedItem('a')], nextCursor: 'next'),
                )
              : pending.future,
        ),
      );

      final first = controller().loadMore();
      final second = controller().loadMore();

      expect(state().loadingMore, isTrue);
      expect(feed.cursors, [null, 'next']);

      pending.complete(FeedBatch(items: [testFeedItem('b')]));
      await Future.wait([first, second]);

      expect(state().entries, hasLength(2));
    });

    test('stops when there is no next cursor', () async {
      await start(
        FakeFeedRepository.paged([
          [testFeedItem('a')],
        ]),
      );

      await controller().loadMore();

      expect(feed.cursors, [null]);
      expect(state().reachedEnd, isTrue);
    });

    test('a failure keeps the cards and waits for an explicit retry', () async {
      var failing = true;
      await start(
        FakeFeedRepository((cursor) async {
          if (cursor == null) {
            return FeedBatch(items: [testFeedItem('a')], nextCursor: 'next');
          }
          if (failing) {
            throw const AppFailure.network();
          }
          return FeedBatch(items: [testFeedItem('b')]);
        }),
      );

      await controller().loadMore();

      expect(state().entries, hasLength(1));
      expect(state().loadMoreFailure, const AppFailure.network());
      expect(state().loadingMore, isFalse);

      await controller().loadMore();

      expect(feed.cursors, [null, 'next']);

      failing = false;
      await controller().retryLoadMore();

      expect(state().entries, hasLength(2));
      expect(state().loadMoreFailure, isNull);
      expect(state().reachedEnd, isTrue);
    });

    test('a failed first load is an error the page can retry', () async {
      feed = FakeFeedRepository((_) async => throw const AppFailure.network());
      container = await testContainer(feed: feed)
        ..listen(feedControllerProvider, (_, _) {});

      await expectLater(
        container.read(feedControllerProvider.future),
        throwsA(const AppFailure.network()),
      );
      expect(feed.cursors, [null]);
    });
  });

  group('layout variants', () {
    test('alternate between equal piece counts, across pages', () async {
      await start(
        FakeFeedRepository.paged([
          [
            testFeedItem('a0'),
            testFeedItem('a1'),
            testFeedItem('a2'),
            testFeedItem('a3', roles: fourPieces),
          ],
          [
            testFeedItem('b0', roles: fourPieces),
            testFeedItem('b1', roles: fivePieces),
            testFeedItem('b2'),
          ],
        ]),
      );

      await controller().loadMore();

      expect(
        [for (final entry in state().entries) entry.variant],
        [
          GridVariant.a,
          GridVariant.b,
          GridVariant.a,
          GridVariant.a,
          GridVariant.b,
          GridVariant.a,
          GridVariant.a,
        ],
      );
      expect(
        [for (final entry in state().entries) entry.layout],
        [
          OutfitGridLayout.hero3,
          OutfitGridLayout.stack3,
          OutfitGridLayout.hero3,
          OutfitGridLayout.hero4,
          OutfitGridLayout.split4,
          OutfitGridLayout.cascade5,
          OutfitGridLayout.hero3,
        ],
      );
    });

    test('a toggle never changes a layout', () async {
      await start(
        FakeFeedRepository.paged([
          [testFeedItem('a'), testFeedItem('b')],
        ]),
      );
      final before = [for (final entry in state().entries) entry.layout];

      await controller().toggleLike('a');

      expect([for (final entry in state().entries) entry.layout], before);
    });

    test('outfits outside 3 to 5 pieces use the nearest layouts', () async {
      await start(
        FakeFeedRepository.paged([
          [
            testFeedItem('a', roles: const [GarmentRole.top]),
            testFeedItem('b', roles: [...fivePieces, GarmentRole.fullBody]),
          ],
        ]),
      );

      expect(
        [for (final entry in state().entries) entry.layout],
        [OutfitGridLayout.hero3, OutfitGridLayout.cascade5],
      );
    });
  });

  group('like and save wiring', () {
    setUp(() async {
      await start(
        FakeFeedRepository.paged([
          [testFeedItem('a'), testFeedItem('b')],
        ]),
      );
    });

    test('a like updates the card and leaves the others alone', () async {
      await controller().toggleLike('a');

      expect(engagementOf('a').likedByViewer, isTrue);
      expect(engagementOf('a').likeCount, 13);
      expect(engagementOf('b'), testEngagement);
      expect(interactions.calls, [('a', 'like', true)]);
    });

    test('a save updates the card', () async {
      await controller().toggleSave('a');

      expect(engagementOf('a').savedByViewer, isTrue);
      expect(interactions.calls, [('a', 'save', true)]);
    });
  });

  group('swing bookkeeping', () {
    setUp(() async {
      await start(
        FakeFeedRepository.paged([
          [testFeedItem('a'), testFeedItem('b')],
        ]),
      );
    });

    test('an outfit has not swung until it is marked', () {
      expect(controller().hasSwung('a'), isFalse);

      controller().markSwung('a');

      expect(controller().hasSwung('a'), isTrue);
      expect(controller().hasSwung('b'), isFalse);
    });

    test('marking never changes the feed state', () {
      final before = state();

      controller().markSwung('a');

      expect(state(), same(before));
    });

    test('a like does not clear it', () async {
      controller().markSwung('a');

      await controller().toggleLike('a');

      expect(controller().hasSwung('a'), isTrue);
    });

    test('a new controller starts a new session', () async {
      controller().markSwung('a');

      container.invalidate(feedControllerProvider);
      await container.read(feedControllerProvider.future);

      expect(controller().hasSwung('a'), isFalse);
    });

    test('a replaced outfit keeps its swung mark', () {
      controller().markSwung('a');

      container
          .read(outfitReplacementsProvider.notifier)
          .replace('a', testOutfit('a2'));

      expect(controller().hasSwung('a2'), isTrue);
      expect(controller().hasSwung('a'), isFalse);
    });
  });

  group('outfit replacements', () {
    void replace(String previousId, Outfit next) => container
        .read(outfitReplacementsProvider.notifier)
        .replace(previousId, next);

    test('a hidden feed misses no replacement', () async {
      container = await testContainer(
        feed: FakeFeedRepository.paged([
          [testFeedItem('a')],
        ]),
      );
      final subscription = container.listen(feedControllerProvider, (_, _) {});
      await container.read(feedControllerProvider.future);
      subscription.pause();
      final swapped = testOutfit('a2');

      replace('a', swapped);
      replace(
        'a2',
        swapped.copyWith(
          engagement: swapped.engagement.copyWith(likedByViewer: true),
        ),
      );
      subscription.resume();

      expect(ids(), ['a2']);
      expect(engagementOf('a2').likedByViewer, isTrue);
    });

    test('a replacement takes the card in place', () async {
      await start(
        FakeFeedRepository.paged([
          [testFeedItem('a'), testFeedItem('b'), testFeedItem('c')],
        ]),
      );

      replace('b', testOutfit('b2'));

      expect(ids(), ['a', 'b2', 'c']);
    });

    test('the same piece count keeps the variant', () async {
      await start(
        FakeFeedRepository.paged([
          [testFeedItem('a'), testFeedItem('b'), testFeedItem('c')],
        ]),
      );
      final before = [for (final entry in state().entries) entry.variant];

      replace('b', testOutfit('b2'));

      expect([for (final entry in state().entries) entry.variant], before);
    });

    test('a changed piece count picks the variant again', () async {
      await start(
        FakeFeedRepository.paged([
          [
            testFeedItem('a', roles: fourPieces),
            testFeedItem('b'),
            testFeedItem('c'),
          ],
        ]),
      );

      replace('b', testOutfit('b2', roles: fourPieces));

      expect(state().entries[1].variant, GridVariant.b);
      expect(state().entries[1].layout, OutfitGridLayout.split4);
      expect(state().entries[0].variant, GridVariant.a);
      expect(state().entries[2].variant, GridVariant.b);
    });

    test('the first card can change its piece count', () async {
      await start(
        FakeFeedRepository.paged([
          [testFeedItem('a'), testFeedItem('b')],
        ]),
      );

      replace('a', testOutfit('a2', roles: fourPieces));

      expect(ids(), ['a2', 'b']);
      expect(state().entries[0].variant, GridVariant.a);
    });

    test('a changed count with no matching neighbour starts at A', () async {
      await start(
        FakeFeedRepository.paged([
          [testFeedItem('a'), testFeedItem('b')],
        ]),
      );

      replace('b', testOutfit('b2', roles: fivePieces));

      expect(state().entries[1].variant, GridVariant.a);
      expect(state().entries[1].layout, OutfitGridLayout.cascade5);
    });

    test('an unknown id is ignored', () async {
      await start(
        FakeFeedRepository.paged([
          [testFeedItem('a')],
        ]),
      );
      final before = state();

      replace('missing', testOutfit('x'));

      expect(state(), same(before));
    });

    test('undo restores the previous outfit', () async {
      await start(
        FakeFeedRepository.paged([
          [testFeedItem('a'), testFeedItem('b')],
        ]),
      );
      final original = state().entries[1].outfit;

      replace('b', testOutfit('b2'));
      replace('b2', original);

      expect(state().entries[1].outfit, original);
    });

    test('an engagement replacement updates the card', () async {
      await start(
        FakeFeedRepository.paged([
          [testFeedItem('a'), testFeedItem('b')],
        ]),
      );
      final liked = state().entries[0].outfit.copyWith(
        engagement: const Engagement(
          likeCount: 99,
          likedByViewer: true,
          savedByViewer: true,
        ),
      );

      replace('a', liked);

      expect(engagementOf('a').likeCount, 99);
      expect(engagementOf('a').savedByViewer, isTrue);
      expect(ids(), ['a', 'b']);
    });

    test('a toggle after a replacement acts on the new outfit', () async {
      await start(
        FakeFeedRepository.paged([
          [testFeedItem('a')],
        ]),
      );

      replace('a', testOutfit('a2'));
      await controller().toggleLike('a2');

      expect(interactions.calls, [('a2', 'like', true)]);
      expect(engagementOf('a2').likedByViewer, isTrue);
    });
  });
}
