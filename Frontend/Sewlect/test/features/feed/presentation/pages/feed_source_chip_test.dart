import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/features/feed/feed.dart';
import 'package:sewlect/features/feed/presentation/widgets/outfit_card.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_feed_repository.dart';
import '../../../../helpers/outfit_fixtures.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  final labels = {
    FeedSource.forYou: testL10n.feedSourceForYou,
    FeedSource.newStyles: testL10n.feedSourceNewStyles,
    FeedSource.likedByOthers: testL10n.feedSourceLikedByOthers,
  };

  List<FeedItem> threeSources() => [
    testFeedItem('a', source: FeedSource.forYou),
    testFeedItem('b', source: FeedSource.newStyles),
    testFeedItem('c', source: FeedSource.likedByOthers),
  ];

  Future<void> pumpFeed(
    WidgetTester tester, {
    required List<FeedItem> items,
    double width = 411,
    double height = 844,
    double textScale = 1,
  }) async {
    tester.view
      ..physicalSize = Size(width, height) * goldenPixelRatio
      ..devicePixelRatio = goldenPixelRatio;
    addTearDown(tester.view.reset);
    final container = await testContainer(
      feed: FakeFeedRepository.paged([items]),
    );
    await tester.pumpWidget(
      pageHarness(
        container,
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: Material(
              type: MaterialType.transparency,
              child: FeedPage(onOpenOutfit: (_) {}),
            ),
          ),
        ),
        disableAnimations: true,
      ),
    );
    await settleAssets(tester);
  }

  Finder cardOf(int index) => find.byType(OutfitCard).at(index);

  Finder chipIn(Finder card, String label) => find.descendant(
    of: card,
    matching: find.widgetWithText(SewlectChip, label),
  );

  group('the source chip', () {
    testWidgets('each card names where it came from', (tester) async {
      await pumpFeed(tester, items: threeSources(), height: 2400);

      expect(find.byType(OutfitCard), findsNWidgets(3));
      final sources = labels.entries.toList();
      for (var index = 0; index < sources.length; index++) {
        final label = sources[index].value;
        expect(chipIn(cardOf(index), label), findsOneWidget, reason: label);
        for (final other in labels.values.where((other) => other != label)) {
          expect(chipIn(cardOf(index), other), findsNothing, reason: other);
        }
      }
    });

    testWidgets('a card without a source has no chip', (tester) async {
      await pumpFeed(tester, items: [testFeedItem('a')]);

      expect(find.byType(OutfitCard), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(OutfitCard),
          matching: find.byType(SewlectChip),
        ),
        findsNothing,
      );
    });

    testWidgets('a tap on the chip is a tap on the card', (tester) async {
      var opened = 0;
      tester.view
        ..physicalSize = const Size(411, 844) * goldenPixelRatio
        ..devicePixelRatio = goldenPixelRatio;
      addTearDown(tester.view.reset);
      final container = await testContainer(
        feed: FakeFeedRepository.paged([threeSources()]),
      );
      await tester.pumpWidget(
        pageHarness(
          container,
          Material(
            type: MaterialType.transparency,
            child: FeedPage(onOpenOutfit: (_) => opened++),
          ),
          disableAnimations: true,
        ),
      );
      await settleAssets(tester);

      // A tap on the chip falls through to the card.
      await tester.tap(
        find.widgetWithText(SewlectChip, testL10n.feedSourceForYou),
      );
      await tester.pump();

      expect(opened, 1);
    });

    testWidgets('the spoken summary starts with the source, once', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpFeed(tester, items: threeSources(), height: 2400);

      final spoken = [
        for (var index = 0; index < 3; index++)
          tester.getSemantics(cardOf(index)).label,
      ];

      expect(spoken[0], startsWith('${testL10n.feedSourceForYou}. '));
      expect(spoken[1], startsWith('${testL10n.feedSourceNewStyles}. '));
      expect(spoken[2], startsWith('${testL10n.feedSourceLikedByOthers}. '));
      for (final (index, label) in labels.values.indexed) {
        expect(label.allMatches(spoken[index]), hasLength(1));
      }
      semantics.dispose();
    });

    testWidgets('large text moves the chip under the bar, uncut, at the end', (
      tester,
    ) async {
      await pumpFeed(
        tester,
        items: [testFeedItem('a', source: FeedSource.likedByOthers)],
        width: 360,
        height: 1400,
        textScale: 2,
      );

      final card = cardOf(0);
      final chip = chipIn(card, testL10n.feedSourceLikedByOthers);
      expect(chip, findsOneWidget);
      final bar = find.descendant(
        of: card,
        matching: find.byType(EngagementBar),
      );
      expect(
        tester.getTopLeft(chip).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(bar).dy),
      );
      // The bar stays at the start and the chip is at the end, with the same
      // margin on both sides.
      final startMargin =
          tester.getTopLeft(bar).dx - tester.getTopLeft(card).dx;
      final endMargin =
          tester.getTopRight(card).dx - tester.getTopRight(chip).dx;
      expect(endMargin, closeTo(startMargin, 0.5));
      expect(
        tester.getTopLeft(chip).dx,
        greaterThan(tester.getTopLeft(bar).dx),
      );
      final text = find.descendant(
        of: chip,
        matching: find.text(testL10n.feedSourceLikedByOthers),
      );
      final paragraph = tester.renderObject<RenderParagraph>(text);
      expect(paragraph.didExceedMaxLines, isFalse);
      expect(
        tester.getSize(chip).width,
        greaterThanOrEqualTo(paragraph.size.width),
      );
    });

    testWidgets('at normal size the chip shares the row with the bar', (
      tester,
    ) async {
      await pumpFeed(
        tester,
        items: [testFeedItem('a', source: FeedSource.newStyles)],
        width: 360,
      );

      final card = cardOf(0);
      final chip = chipIn(card, testL10n.feedSourceNewStyles);
      final bar = find.descendant(
        of: card,
        matching: find.byType(EngagementBar),
      );
      expect(tester.getCenter(chip).dy, closeTo(tester.getCenter(bar).dy, 2));
      expect(
        tester.getTopLeft(chip).dx,
        greaterThan(tester.getTopRight(bar).dx),
      );
      final startMargin =
          tester.getTopLeft(bar).dx - tester.getTopLeft(card).dx;
      expect(
        tester.getTopRight(card).dx - tester.getTopRight(chip).dx,
        closeTo(startMargin, 0.5),
      );
    });
  });

  group('goldens', () {
    for (final width in [360.0, 411.0]) {
      testWidgets(
        'one card per source at ${width.toInt()} dp',
        tags: goldenTag,
        (tester) async {
          await pumpFeed(
            tester,
            items: threeSources(),
            width: width,
            height: 1750,
          );

          await expectScreenGolden('feed_sources_${width.toInt()}');
        },
      );
    }

    testWidgets('large text wraps the chip', tags: goldenTag, (tester) async {
      await pumpFeed(
        tester,
        items: [testFeedItem('a', source: FeedSource.likedByOthers)],
        width: 360,
        height: 1400,
        textScale: 2,
      );

      await expectScreenGolden('feed_source_large_text_360');
    });
  });
}
