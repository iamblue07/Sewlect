import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/error/app_failure_messages.dart';
import 'package:sewlect/features/feed/feed.dart';
import 'package:sewlect/features/feed/presentation/state/feed_tag_sway.dart';
import 'package:sewlect/features/feed/presentation/state/feed_tuning.dart';
import 'package:sewlect/features/feed/presentation/widgets/building_feed_view.dart';
import 'package:sewlect/features/feed/presentation/widgets/feed_skeleton.dart';
import 'package:sewlect/features/feed/presentation/widgets/outfit_card.dart';
import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect/features/profile/profile.dart';
import 'package:sewlect/features/social/social.dart';
import 'package:sewlect_ui/sewlect_ui.dart';
import 'package:sewlect_ui/testing.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_feed_repository.dart';
import '../../../../helpers/fake_interaction_repository.dart';
import '../../../../helpers/fake_profile_repository.dart';
import '../../../../helpers/fake_share_sheet.dart';
import '../../../../helpers/outfit_fixtures.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  const settle = Duration(milliseconds: 300);

  final styledProfile = FakeProfileRepository(
    profile: const UserProfile(
      styleTags: [
        StyleTag(id: 't1', name: 'minimalist'),
        StyleTag(id: 't2', name: 'preppy'),
      ],
    ),
  );

  Widget feedPage([ValueChanged<Outfit>? onOpenOutfit]) => Material(
    type: MaterialType.transparency,
    child: FeedPage(onOpenOutfit: onOpenOutfit ?? (_) {}),
  );

  Future<ProviderContainer> pumpFeed(
    WidgetTester tester, {
    required FakeFeedRepository feed,
    FakeInteractionRepository? interactions,
    bool disableAnimations = false,
  }) async {
    usePhoneView(tester);
    final container = await testContainer(
      feed: feed,
      interactions: interactions,
      profile: styledProfile,
    );
    await tester.pumpWidget(
      pageHarness(container, feedPage(), disableAnimations: disableAnimations),
    );
    return container;
  }

  List<OutfitGridLayout> layouts(WidgetTester tester) => [
    for (final grid in tester.widgetList<OutfitGrid>(find.byType(OutfitGrid)))
      grid.layout,
  ];

  group('first load', () {
    testWidgets('skeletons first, then building your feed, then cards', (
      tester,
    ) async {
      final page = Completer<FeedBatch>();
      await pumpFeed(tester, feed: FakeFeedRepository((_) => page.future));

      expect(find.byType(FeedSkeleton), findsOneWidget);
      expect(find.byType(BuildingFeedView), findsNothing);

      await tester.pump(FeedTuning.buildingDelay - settle);
      expect(find.byType(FeedSkeleton), findsOneWidget);

      await tester.pump(settle);
      await tester.pump(settle);
      expect(find.byType(BuildingFeedView), findsOneWidget);
      expect(find.text(testL10n.feedBuildingTitle), findsOneWidget);
      expect(find.text(testL10n.feedBuildingLine), findsOneWidget);
      await settleAssets(tester, animating: true);
      expect(find.text('minimalist'), findsOneWidget);
      expect(find.text('preppy'), findsOneWidget);

      page.complete(FeedBatch(items: [testFeedItem('a'), testFeedItem('b')]));
      await settleAssets(tester);

      expect(find.byType(BuildingFeedView), findsNothing);
      expect(find.byType(FeedSkeleton), findsNothing);
      expect(find.byType(OutfitCard), findsNWidgets(2));
    });

    testWidgets('a warm load never shows the building view', (tester) async {
      await pumpFeed(
        tester,
        feed: FakeFeedRepository.paged([
          [testFeedItem('a')],
        ]),
      );

      await tester.pump();
      await tester.pump(FeedTuning.buildingDelay * 2);

      expect(find.byType(BuildingFeedView), findsNothing);
      expect(find.byType(OutfitCard), findsOneWidget);
      await settleAssets(tester);
    });

    testWidgets('a failure shows the error state, and retry recovers', (
      tester,
    ) async {
      var failing = true;
      final feed = FakeFeedRepository.paged([
        [testFeedItem('a')],
      ]);
      final served = feed.handler;
      feed.handler = (cursor) => failing
          ? Future.error(const AppFailure.network(correlationId: 'corr-9'))
          : served(cursor);
      await pumpFeed(tester, feed: feed);
      await settleAssets(tester);

      expect(
        find.text(const AppFailure.network().userMessage(testL10n)),
        findsOneWidget,
      );
      expect(find.text(testL10n.failureRetry), findsOneWidget);

      await tester.tap(find.text(testL10n.toastDetails));
      await tester.pump();
      expect(find.text(testL10n.toastReference('corr-9')), findsOneWidget);

      failing = false;
      await tester.tap(find.text(testL10n.failureRetry));
      await settleAssets(tester);

      expect(find.byType(OutfitCard), findsOneWidget);
      expect(find.text(testL10n.failureRetry), findsNothing);
    });

    testWidgets('an empty first page shows the empty state with a retry', (
      tester,
    ) async {
      final feed = FakeFeedRepository.paged(const [[]]);
      await pumpFeed(tester, feed: feed);
      await settleAssets(tester);

      expect(find.text(testL10n.feedEmpty), findsOneWidget);

      await tester.tap(find.text(testL10n.failureRetry));
      await settleAssets(tester);

      expect(feed.cursors, [null, null]);
    });
  });

  group('cards', () {
    testWidgets('consecutive cards of one piece count alternate layouts', (
      tester,
    ) async {
      await pumpFeed(
        tester,
        feed: FakeFeedRepository.paged([
          [testFeedItem('a'), testFeedItem('b')],
        ]),
      );
      await settleAssets(tester);

      expect(layouts(tester), [
        OutfitGridLayout.hero3,
        OutfitGridLayout.stack3,
      ]);
    });

    testWidgets('a card is one node summarising the outfit', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpFeed(
        tester,
        feed: FakeFeedRepository.paged([
          [testFeedItem('a')],
        ]),
      );
      await settleAssets(tester);

      expect(
        find.bySemanticsLabel(testL10n.feedCardSummaryMatch(3, '€187', 88)),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(RegExp('^${testL10n.feedLike}')),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel(testL10n.feedSave), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('the share button shares the outfit link', (tester) async {
      final sheet = FakeShareSheet();
      usePhoneView(tester);
      final container = await testContainer(
        feed: FakeFeedRepository.paged([
          [testFeedItem('a')],
        ]),
        share: sheet,
        profile: styledProfile,
      );
      await tester.pumpWidget(pageHarness(container, feedPage()));
      await settleAssets(tester);

      final share = find.byWidgetPredicate(
        (widget) =>
            widget is SewlectIconButton &&
            widget.semanticLabel == testL10n.outfitShare,
      );
      await tester.ensureVisible(share);
      await tester.pumpAndSettle();
      await tester.tap(share);
      await tester.pump();

      expect(
        sheet.shared.single.text,
        testL10n.outfitShareText('https://share.test/o/a'),
      );
    });

    testWidgets('liking updates the card at once and calls the server', (
      tester,
    ) async {
      final interactions = FakeInteractionRepository();
      await pumpFeed(
        tester,
        feed: FakeFeedRepository.paged([
          [testFeedItem('a')],
        ]),
        interactions: interactions,
      );
      await settleAssets(tester);

      expect(find.text('12'), findsOneWidget);

      await tester.tap(find.text('12').first);
      await tester.pump();

      expect(find.text('13'), findsOneWidget);
      expect(interactions.calls, [('a', 'like', true)]);
      await settleAssets(tester);
    });

    testWidgets('a failed like rolls back and shows a toast', (tester) async {
      final interactions = FakeInteractionRepository()
        ..likeHandler = (_, {required liked}) async =>
            throw const AppFailure.network();
      await pumpFeed(
        tester,
        feed: FakeFeedRepository.paged([
          [testFeedItem('a')],
        ]),
        interactions: interactions,
      );
      await settleAssets(tester);

      await tester.tap(find.text('12').first);
      await settleAssets(tester, animating: true);

      expect(find.text('12'), findsOneWidget);
      expect(
        find.text(const AppFailure.network().userMessage(testL10n)),
        findsOneWidget,
      );

      await tester.pump(const ToastSpec().errorDisplay + settle);
      await tester.pumpAndSettle();
    });

    testWidgets('a product image that fails falls back to the name', (
      tester,
    ) async {
      usePhoneView(tester);
      final container = await testContainer(
        feed: FakeFeedRepository.paged([
          [testFeedItem('a')],
        ]),
        imageFactory: (_, _) => const FailingImage(),
      );
      await tester.pumpWidget(pageHarness(container, feedPage()));
      await settleAssets(tester);

      expect(find.text('Piece top'), findsOneWidget);
      expect(find.text('Piece bottom'), findsOneWidget);
      expect(find.text('Piece footwear'), findsOneWidget);
    });
  });

  group('paging', () {
    testWidgets('a short first page loads the next one on its own', (
      tester,
    ) async {
      final feed = FakeFeedRepository.paged([
        [testFeedItem('a')],
        [testFeedItem('b')],
      ]);
      await pumpFeed(tester, feed: feed);
      await settleAssets(tester);

      expect(feed.cursors.take(2), [null, 'page-1']);
      expect(find.byType(OutfitCard), findsNWidgets(2));
    });

    testWidgets('a load-more failure shows an inline retry', (tester) async {
      var failing = true;
      final feed = FakeFeedRepository((cursor) async {
        if (cursor == null) {
          return FeedBatch(items: [testFeedItem('a')], nextCursor: 'next');
        }
        if (failing) {
          throw const AppFailure.network();
        }
        return FeedBatch(items: [testFeedItem('b')]);
      });
      await pumpFeed(tester, feed: feed);
      await settleAssets(tester);

      expect(find.byType(OutfitCard), findsOneWidget);
      expect(find.text(testL10n.failureRetry), findsOneWidget);
      expect(feed.cursors, [null, 'next']);

      failing = false;
      await tester.tap(find.text(testL10n.failureRetry));
      await settleAssets(tester);

      expect(find.byType(OutfitCard), findsNWidgets(2));
      expect(find.text(testL10n.failureRetry), findsNothing);
    });
  });

  group('having nothing new', () {
    late List<List<FeedItem>> queue;
    late FakeFeedRepository feed;

    setUp(() {
      queue = [
        [testFeedItem('a')],
      ];
      feed = FakeFeedRepository(
        (_) async => FeedBatch(items: queue.isEmpty ? [] : queue.removeAt(0)),
      );
    });

    final lookAgain = find.ancestor(
      of: find.text(testL10n.feedLookAgain),
      matching: find.byType(SewlectButton),
    );

    testWidgets('the end says so and offers to look again', (tester) async {
      await pumpFeed(tester, feed: feed);
      await settleAssets(tester);

      expect(find.text(testL10n.feedEndTitle), findsOneWidget);
      expect(find.text(testL10n.feedEndBody), findsOneWidget);
      expect(lookAgain, findsOneWidget);
      expect(tester.widget<SewlectButton>(lookAgain).onPressed, isNotNull);
    });

    testWidgets('it does not ask again on its own', (tester) async {
      await pumpFeed(tester, feed: feed);
      await settleAssets(tester);
      final asked = feed.cursors.length;

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
      await settleAssets(tester);

      expect(feed.cursors.length, asked);
    });

    testWidgets('look again appends what arrived meanwhile', (tester) async {
      await pumpFeed(tester, feed: feed);
      await settleAssets(tester);
      queue.add([testFeedItem('b')]);

      await tester.tap(lookAgain);
      await settleAssets(tester);

      expect(find.byType(OutfitCard), findsNWidgets(2));
      expect(find.text(testL10n.feedEndTitle), findsNothing);
    });

    testWidgets('finding nothing waits ten seconds before the next ask', (
      tester,
    ) async {
      await pumpFeed(tester, feed: feed);
      await settleAssets(tester);

      await tester.tap(lookAgain);
      await settleAssets(tester);

      expect(find.text(testL10n.feedEndTitle), findsOneWidget);
      expect(tester.widget<SewlectButton>(lookAgain).onPressed, isNull);

      await tester.pump(FeedTuning.lookAgainCooldown);

      expect(tester.widget<SewlectButton>(lookAgain).onPressed, isNotNull);
    });
  });

  group('opening', () {
    testWidgets('tapping a card opens its outfit', (tester) async {
      final opened = <String>[];
      usePhoneView(tester);
      final container = await testContainer(
        feed: FakeFeedRepository.paged([
          [testFeedItem('a'), testFeedItem('b')],
        ]),
      );
      await tester.pumpWidget(
        pageHarness(
          container,
          feedPage((outfit) => opened.add(outfit.outfitId)),
        ),
      );
      await settleAssets(tester);

      await tester.tapAt(tester.getTopLeft(find.byType(OutfitGrid).first));
      await tester.pump();

      expect(opened, ['a']);
    });

    testWidgets('the toggles do not open it', (tester) async {
      final opened = <String>[];
      usePhoneView(tester);
      final container = await testContainer(
        feed: FakeFeedRepository.paged([
          [testFeedItem('a')],
        ]),
      );
      await tester.pumpWidget(
        pageHarness(
          container,
          feedPage((outfit) => opened.add(outfit.outfitId)),
        ),
      );
      await settleAssets(tester);

      await tester.tap(
        find
            .descendant(
              of: find.byType(EngagementBar),
              matching: find.byType(SewlectPressable),
            )
            .first,
      );
      await tester.pump();

      expect(opened, isEmpty);
    });
  });

  group('hang tag swing', () {
    late FakeFeedRepository many;

    // The feed serves its page once, so each test needs its own.
    setUp(() {
      many = FakeFeedRepository.paged([
        [for (var index = 0; index < 8; index++) testFeedItem('o$index')],
      ]);
    });

    double angleOf(WidgetTester tester, int index) {
      final transform = tester.widget<Transform>(
        find
            .descendant(
              of: find.byType(HangTag).at(index),
              matching: find.byType(Transform),
            )
            .first,
      );
      return math.asin(transform.transform.storage[1]) * 180 / math.pi;
    }

    List<bool> swings(WidgetTester tester) => [
      for (final tag in tester.widgetList<HangTag>(find.byType(HangTag)))
        tag.swing,
    ];

    Future<void> scrollBy(WidgetTester tester, double dy) async {
      await tester.drag(find.byType(CustomScrollView), Offset(0, -dy));
      await tester.pump();
      await tester.pump();
    }

    testWidgets('a card built off screen waits until it is in view', (
      tester,
    ) async {
      usePhoneView(tester);
      tester.view.physicalSize = const Size(390, 600) * goldenPixelRatio;
      final container = await testContainer(feed: many);
      await tester.pumpWidget(pageHarness(container, feedPage()));
      await settleAssets(tester, animating: true);
      await tester.pump();

      expect(swings(tester), [true, false]);

      await scrollBy(tester, 300);

      expect(swings(tester), [true, true]);
    });

    testWidgets('a visible card starts at rest and is pushed', (tester) async {
      await pumpFeed(tester, feed: many);
      await tester.pump();
      await tester.pump();
      await tester.pump();

      expect(angleOf(tester, 0), closeTo(0, 0.01));

      await tester.pump(const Duration(milliseconds: 150));

      expect(angleOf(tester, 0).abs(), greaterThan(0.5));
    });

    testWidgets('only the cards in view are registered for the sway', (
      tester,
    ) async {
      usePhoneView(tester);
      tester.view.physicalSize = const Size(390, 600) * goldenPixelRatio;
      final container = await testContainer(feed: many);
      await tester.pumpWidget(pageHarness(container, feedPage()));
      await settleAssets(tester, animating: true);
      await tester.pump();

      final sway = FeedTagSway.maybeOf(
        tester.element(find.byType(OutfitCard).first),
      )!;
      final onScreen = [
        for (final card in tester.widgetList(find.byType(OutfitCard)))
          if (tester
              .getRect(find.byWidget(card))
              .overlaps(const Rect.fromLTWH(0, 0, 390, 600)))
            card,
      ];

      expect(sway.visibleCount, onScreen.length);
      expect(
        find.byType(OutfitCard).evaluate().length,
        greaterThanOrEqualTo(sway.visibleCount),
      );
    });

    testWidgets('away and back does not swing it again', (tester) async {
      await pumpFeed(tester, feed: many);
      await settleAssets(tester, animating: true);
      await tester.pumpAndSettle();

      await scrollBy(tester, 5000);
      await tester.pumpAndSettle();
      // Back exactly to the top: pulling past it would refresh the feed.
      final top = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .pixels;
      await scrollBy(tester, -top);
      await tester.pump();

      expect(swings(tester).first, isFalse);
      expect(angleOf(tester, 0), closeTo(0, 0.01));
    });

    testWidgets('a like gives the tag a smaller push', (tester) async {
      await pumpFeed(tester, feed: many);
      await settleAssets(tester, animating: true);
      await tester.pumpAndSettle();
      expect(angleOf(tester, 0), closeTo(0, 0.01));

      await tester.tap(
        find
            .descendant(
              of: find.byType(EngagementBar).first,
              matching: find.byType(SewlectPressable),
            )
            .first,
      );
      await tester.pump();

      var peak = 0.0;
      for (var step = 0; step < 100; step++) {
        await tester.pump(const Duration(milliseconds: 10));
        peak = math.max(peak, angleOf(tester, 0).abs());
      }

      expect(peak, greaterThan(1.5));
      expect(peak, lessThan(const MotionSpec().tagFirstViewPeak));
    });

    testWidgets('an unlike does not push the tag', (tester) async {
      final liked = testFeedItem(
        'o0',
        engagement: const Engagement(
          likeCount: 12,
          likedByViewer: true,
          savedByViewer: false,
        ),
      );
      await pumpFeed(
        tester,
        feed: FakeFeedRepository.paged([
          [liked, testFeedItem('o1')],
        ]),
      );
      await settleAssets(tester, animating: true);
      await tester.pumpAndSettle();

      await tester.tap(find.text('12').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(angleOf(tester, 0), closeTo(0, 0.01));
    });

    testWidgets('reduced motion never swings', (tester) async {
      await pumpFeed(tester, feed: many, disableAnimations: true);
      await tester.pump();
      await tester.pump();
      await tester.pump();

      expect(angleOf(tester, 0), closeTo(0, 0.001));
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  });

  group('goldens', () {
    testWidgets('skeleton', tags: goldenTag, (tester) async {
      await pumpFeed(
        tester,
        feed: FakeFeedRepository((_) => Completer<FeedBatch>().future),
        disableAnimations: true,
      );
      await settleAssets(tester);

      await expectScreenGolden('feed_skeleton');
    });

    testWidgets('building your feed', tags: goldenTag, (tester) async {
      await pumpFeed(
        tester,
        feed: FakeFeedRepository((_) => Completer<FeedBatch>().future),
        disableAnimations: true,
      );
      await tester.pump(FeedTuning.buildingDelay);
      await settleAssets(tester);

      expect(find.byType(BuildingFeedView), findsOneWidget);
      await expectScreenGolden('feed_building');
    });

    testWidgets('two cards, one per layout variant', tags: goldenTag, (
      tester,
    ) async {
      await pumpFeed(
        tester,
        feed: FakeFeedRepository.paged([
          [
            testFeedItem('a'),
            testFeedItem(
              'b',
              engagement: const Engagement(
                likeCount: 31,
                likedByViewer: true,
                savedByViewer: true,
              ),
            ),
          ],
        ]),
        disableAnimations: true,
      );
      await settleAssets(tester);

      await expectScreenGolden('feed_cards');
    });

    testWidgets('the end of the feed', tags: goldenTag, (tester) async {
      await pumpFeed(
        tester,
        feed: FakeFeedRepository.paged([
          [testFeedItem('a')],
        ]),
        disableAnimations: true,
      );
      await settleAssets(tester);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -2000));
      await settleAssets(tester);

      expect(find.text(testL10n.feedEndTitle), findsOneWidget);
      await expectScreenGolden('feed_end');
    });

    testWidgets('the end after looking again', tags: goldenTag, (tester) async {
      final feed = FakeFeedRepository.paged([
        [testFeedItem('a')],
      ]);
      await pumpFeed(tester, feed: feed, disableAnimations: true);
      await settleAssets(tester);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -2000));
      await settleAssets(tester);
      await tester.tap(find.text(testL10n.feedLookAgain));
      await settleAssets(tester);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -2000));
      await settleAssets(tester);

      await expectScreenGolden('feed_end_cooling_down');
    });

    testWidgets('error state', tags: goldenTag, (tester) async {
      await pumpFeed(
        tester,
        feed: FakeFeedRepository((_) async => throw const AppFailure.network()),
        disableAnimations: true,
      );
      await settleAssets(tester);

      await expectScreenGolden('feed_error');
    });
  });
}
