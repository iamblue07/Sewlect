import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/feed/domain/models/search_prompt.dart';
import 'package:sewlect/features/feed/feed.dart';
import 'package:sewlect/features/feed/presentation/controllers/feed_controller.dart';
import 'package:sewlect/features/feed/presentation/controllers/feed_search_controller.dart';
import 'package:sewlect/features/feed/presentation/state/feed_search_state.dart';
import 'package:sewlect/features/feed/presentation/state/search_stage.dart';
import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect/features/social/social.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_feed_repository.dart';
import '../../../../helpers/fake_feed_search_repository.dart';
import '../../../../helpers/fake_interaction_repository.dart';
import '../../../../helpers/outfit_fixtures.dart';

void main() {
  final prompt = SearchPrompt.tryParse('black jeans')!;
  final other = SearchPrompt.tryParse('a linen shirt')!;

  late FakeFeedRepository feed;
  late FakeInteractionRepository interactions;
  late ProviderContainer container;

  Future<void> start(FakeFeedSearchRepository search) async {
    feed = FakeFeedRepository.paged([
      [testFeedItem('a')],
    ]);
    interactions = FakeInteractionRepository();
    container =
        await testContainer(
            feed: feed,
            feedSearch: search,
            interactions: interactions,
          )
          ..listen(feedSearchControllerProvider, (_, _) {});
  }

  FeedSearchController controller() =>
      container.read(feedSearchControllerProvider.notifier);

  FeedSearchState state() => container.read(feedSearchControllerProvider);

  Future<void> search([SearchPrompt? value]) =>
      controller().search(value ?? prompt, forSomeoneElse: false);

  FeedSearchLoaded loaded() => state() as FeedSearchLoaded;

  Engagement engagementIn(List<FeedEntry> entries, String outfitId) => entries
      .firstWhere((entry) => entry.outfit.outfitId == outfitId)
      .outfit
      .engagement;

  test('searching, then the results with their layouts', () async {
    final answer = Completer<FeedSearchResult>();
    final repository = FakeFeedSearchRepository(
      (_, {required forSomeoneElse}) => answer.future,
    );
    await start(repository);
    expect(state(), const FeedSearchState.idle());

    final done = controller().search(prompt, forSomeoneElse: true);

    expect(
      state(),
      isA<FeedSearchInProgress>()
          .having((s) => s.prompt, 'prompt', prompt)
          .having((s) => s.forSomeoneElse, 'forSomeoneElse', isTrue)
          .having((s) => s.stage, 'stage', SearchStage.reading),
    );

    answer.complete(
      FeedSearchResult(
        outfits: [testOutfit('x'), testOutfit('y'), testOutfit('x')],
        fallback: false,
      ),
    );
    await done;

    expect(repository.calls, [('black jeans', true)]);
    expect(
      [for (final entry in loaded().entries) entry.outfit.outfitId],
      ['x', 'y'],
    );
    expect(
      loaded().entries.map((entry) => entry.variant).toSet(),
      hasLength(2),
    );
    expect(loaded().fallback, isFalse);
    expect(loaded().forSomeoneElse, isTrue);
  });

  test('the stages advance on time and hold at the last', () async {
    await start(FakeFeedSearchRepository.pending());

    fakeAsync((async) {
      SearchStage stage() => (state() as FeedSearchInProgress).stage;
      unawaited(search());

      expect(stage(), SearchStage.reading);
      async.elapse(const Duration(milliseconds: 3999));
      expect(stage(), SearchStage.reading);
      async.elapse(const Duration(milliseconds: 1));
      expect(stage(), SearchStage.finding);
      async.elapse(const Duration(seconds: 5));
      expect(stage(), SearchStage.composing);
      async.elapse(const Duration(minutes: 1));
      expect(stage(), SearchStage.composing);
      controller().reset();
    });
  });

  test('a newer search drops the older answer', () async {
    final answers = <String, Completer<FeedSearchResult>>{};
    await start(
      FakeFeedSearchRepository(
        (value, {required forSomeoneElse}) =>
            (answers[value] = Completer()).future,
      ),
    );

    final first = search();
    final second = search(other);
    answers['a linen shirt']!.complete(
      FeedSearchResult(outfits: [testOutfit('new')], fallback: false),
    );
    await second;
    answers['black jeans']!.complete(
      FeedSearchResult(outfits: [testOutfit('old')], fallback: true),
    );
    await first;

    expect(loaded().prompt, other);
    expect(loaded().entries.single.outfit.outfitId, 'new');
    expect(loaded().fallback, isFalse);
  });

  test('reset during a search drops the answer', () async {
    final answer = Completer<FeedSearchResult>();
    await start(
      FakeFeedSearchRepository((_, {required forSomeoneElse}) => answer.future),
    );

    final done = search();
    controller().reset();
    answer.complete(
      FeedSearchResult(outfits: [testOutfit('x')], fallback: false),
    );
    await done;

    expect(state(), const FeedSearchState.idle());
  });

  test('a fallback answer is kept as one', () async {
    await start(
      FakeFeedSearchRepository.found([testOutfit('x')], fallback: true),
    );

    await search();

    expect(loaded().fallback, isTrue);
  });

  test('an empty answer is a result with no entries', () async {
    await start(FakeFeedSearchRepository.found(const []));

    await search();

    expect(loaded().entries, isEmpty);
  });

  for (final failure in const <AppFailure>[
    AppFailure.rateLimited(),
    AppFailure.upstream(),
    AppFailure.unavailable(),
    AppFailure.network(),
    AppFailure.timedOut(),
  ]) {
    test('$failure keeps the prompt and the choice, and retries', () async {
      var failing = true;
      final repository = FakeFeedSearchRepository((
        _, {
        required forSomeoneElse,
      }) async {
        if (failing) {
          throw failure;
        }
        return FeedSearchResult(outfits: [testOutfit('x')], fallback: false);
      });
      await start(repository);

      await controller().search(prompt, forSomeoneElse: true);

      expect(
        state(),
        isA<FeedSearchFailed>()
            .having((s) => s.failure, 'failure', failure)
            .having((s) => s.prompt, 'prompt', prompt)
            .having((s) => s.forSomeoneElse, 'forSomeoneElse', isTrue),
      );

      failing = false;
      await controller().retry();

      expect(repository.calls, [('black jeans', true), ('black jeans', true)]);
      expect(loaded().entries, hasLength(1));
    });
  }

  test('like and save on results reach the server and the feed', () async {
    await start(FakeFeedSearchRepository.found([testOutfit('a')]));
    container.listen(feedControllerProvider, (_, _) {});
    await container.read(feedControllerProvider.future);
    await search();

    await controller().toggleLike('a');
    await controller().toggleSave('a');

    expect(interactions.calls, [('a', 'like', true), ('a', 'save', true)]);
    expect(engagementIn(loaded().entries, 'a').likedByViewer, isTrue);
    expect(engagementIn(loaded().entries, 'a').savedByViewer, isTrue);
    final feedEntries = container
        .read(feedControllerProvider)
        .requireValue
        .entries;
    expect(engagementIn(feedEntries, 'a').likedByViewer, isTrue);
    expect(engagementIn(feedEntries, 'a').savedByViewer, isTrue);
  });

  test('a like that fails after reset is rolled back in the feed', () async {
    final server = Completer<Engagement>();
    await start(FakeFeedSearchRepository.found([testOutfit('a')]));
    interactions.likeHandler = (_, {required liked}) => server.future;
    container.listen(feedControllerProvider, (_, _) {});
    await container.read(feedControllerProvider.future);
    await search();
    bool likedInFeed() => engagementIn(
      container.read(feedControllerProvider).requireValue.entries,
      'a',
    ).likedByViewer;

    final toggled = controller().toggleLike('a');
    expect(likedInFeed(), isTrue);
    controller().reset();
    server.completeError(const AppFailure.network());
    await toggled;

    expect(likedInFeed(), isFalse);
    expect(state(), const FeedSearchState.idle());
  });

  test('a replacement made elsewhere updates results and feed', () async {
    await start(FakeFeedSearchRepository.found([testOutfit('a')]));
    container.listen(feedControllerProvider, (_, _) {});
    await container.read(feedControllerProvider.future);
    await search();

    container
        .read(outfitReplacementsProvider.notifier)
        .replace('a', testOutfit('edited'));

    expect(loaded().entries.single.outfit.outfitId, 'edited');
    expect(
      container
          .read(feedControllerProvider)
          .requireValue
          .entries
          .single
          .outfit
          .outfitId,
      'edited',
    );
  });

  test('swing marks belong to one results set', () async {
    await start(FakeFeedSearchRepository.found([testOutfit('a')]));
    await search();
    controller().markSwung('a');
    expect(controller().hasSwung('a'), isTrue);

    await search(other);

    expect(controller().hasSwung('a'), isFalse);
  });

  test('search and reset leave the feed untouched', () async {
    await start(FakeFeedSearchRepository.found([testOutfit('x')]));
    container.listen(feedControllerProvider, (_, _) {});
    final before = await container.read(feedControllerProvider.future);

    await search();
    controller().reset();

    expect(container.read(feedControllerProvider).requireValue, same(before));
    expect(feed.cursors, [null]);
  });
}
