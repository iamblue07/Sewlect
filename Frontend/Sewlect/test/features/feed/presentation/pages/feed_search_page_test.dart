import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/feed/feed.dart';
import 'package:sewlect/features/feed/presentation/state/feed_tuning.dart';
import 'package:sewlect/features/feed/presentation/widgets/feed_header.dart';
import 'package:sewlect/features/feed/presentation/widgets/feed_search_header.dart';
import 'package:sewlect/features/feed/presentation/widgets/feed_search_summary.dart';
import 'package:sewlect/features/feed/presentation/widgets/outfit_card.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_feed_repository.dart';
import '../../../../helpers/fake_feed_search_repository.dart';
import '../../../../helpers/outfit_fixtures.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  const prompt = 'black jeans and white sneakers for the weekend';

  late FakeFeedRepository feed;
  late List<String> opened;

  Future<void> pumpPage(
    WidgetTester tester, {
    FakeFeedSearchRepository? search,
    bool disableAnimations = false,
  }) async {
    usePhoneView(tester);
    opened = [];
    feed = FakeFeedRepository.paged([
      [for (var index = 0; index < 8; index++) testFeedItem('o$index')],
    ]);
    final container = await testContainer(
      feed: feed,
      feedSearch:
          search ??
          FakeFeedSearchRepository.found([testOutfit('x'), testOutfit('y')]),
    );
    await tester.pumpWidget(
      pageHarness(
        container,
        Material(
          type: MaterialType.transparency,
          child: FeedPage(
            onOpenOutfit: (outfit) => opened.add(outfit.outfitId),
          ),
        ),
        disableAnimations: disableAnimations,
      ),
    );
    await settleAssets(tester, animating: true);
    await tester.pumpAndSettle();
  }

  Finder header() => find.byType(FeedSearchHeader);

  Finder chip(String label) => find.widgetWithText(SewlectChip, label);

  Finder resetButton() => find.byWidgetPredicate(
    (widget) =>
        widget is SewlectIconButton &&
        widget.semanticLabel == testL10n.feedSearchBackToFeed,
  );

  /// The bar is scrolled off when the header is hidden, so it counts as off
  /// stage.
  TextField field(WidgetTester tester) {
    final shown = find.byType(TextField);
    return tester.widget<TextField>(
      shown.evaluate().isNotEmpty
          ? shown
          : find.byType(TextField, skipOffstage: false).first,
    );
  }

  double offsetOf(WidgetTester tester) => tester
      .state<ScrollableState>(
        find
            .descendant(
              of: find.byType(CustomScrollView),
              matching: find.byType(Scrollable),
            )
            .first,
      )
      .position
      .pixels;

  double headerBottom(WidgetTester tester) => tester
      .getBottomLeft(find.byType(FeedSearchHeader, skipOffstage: false))
      .dy;

  Future<void> drag(WidgetTester tester, double dy) async {
    await tester.drag(find.byType(CustomScrollView), Offset(0, dy));
    await tester.pumpAndSettle();
  }

  Future<void> focusField(WidgetTester tester) async {
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
  }

  Future<void> openKeyboard(WidgetTester tester) async {
    tester.view.viewInsets = const FakeViewPadding(
      bottom: 300 * goldenPixelRatio,
    );
    await tester.pumpAndSettle();
  }

  Future<void> closeKeyboard(WidgetTester tester) async {
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
  }

  Future<void> send(WidgetTester tester, [String text = prompt]) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    await tester.pump();
  }

  Future<void> searchAndSettle(WidgetTester tester) async {
    await focusField(tester);
    await send(tester);
    await settleAssets(tester, animating: true);
    await tester.pumpAndSettle();
  }

  group('header', () {
    testWidgets('hides on scroll down, returns on a short scroll up', (
      tester,
    ) async {
      await pumpPage(tester);
      final resting = headerBottom(tester);

      await drag(tester, -700);
      expect(headerBottom(tester), lessThanOrEqualTo(0));

      await drag(tester, 40);
      expect(headerBottom(tester), moreOrLessEquals(resting, epsilon: 0.5));
      expect(offsetOf(tester), greaterThan(resting));
    });

    testWidgets('reduced motion shows it at once, without the slide', (
      tester,
    ) async {
      await pumpPage(tester, disableAnimations: true);
      final resting = headerBottom(tester);
      await drag(tester, -700);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, 40));
      await tester.pump();

      expect(headerBottom(tester), moreOrLessEquals(resting, epsilon: 0.5));
    });

    testWidgets('focusing it mid-list does not move the list', (tester) async {
      await pumpPage(tester);
      await drag(tester, -700);
      await drag(tester, 40);
      final before = offsetOf(tester);

      await focusField(tester);

      expect(chip(testL10n.feedSearchForMe), findsOneWidget);
      expect(offsetOf(tester), before);
    });

    testWidgets('stays at the top while the bar is focused', (tester) async {
      await pumpPage(tester);
      await focusField(tester);
      await openKeyboard(tester);

      expect(tester.getTopLeft(header()).dy, moreOrLessEquals(0, epsilon: 0.5));
      expect(chip(testL10n.feedSearchForMe), findsOneWidget);
    });

    testWidgets('a drag ends the focus, keeps the text and hides again', (
      tester,
    ) async {
      await pumpPage(tester);
      await focusField(tester);
      await tester.enterText(find.byType(TextField), 'black jeans');
      await tester.pump();

      await drag(tester, -700);

      expect(chip(testL10n.feedSearchForMe), findsNothing);
      expect(field(tester).controller?.text, 'black jeans');
      expect(headerBottom(tester), lessThanOrEqualTo(0));
    });

    testWidgets('closing the keyboard ends the focus and keeps the text', (
      tester,
    ) async {
      await pumpPage(tester);
      await focusField(tester);
      await tester.enterText(find.byType(TextField), 'black jeans');
      await openKeyboard(tester);
      expect(chip(testL10n.feedSearchForMe), findsOneWidget);

      await closeKeyboard(tester);

      expect(chip(testL10n.feedSearchForMe), findsNothing);
      expect(field(tester).controller?.text, 'black jeans');
      final editable = tester.widget<EditableText>(find.byType(EditableText));
      expect(editable.focusNode.hasFocus, isFalse);
    });

    testWidgets('after the keyboard closes the header hides on scroll', (
      tester,
    ) async {
      await pumpPage(tester);
      await focusField(tester);
      await openKeyboard(tester);
      await closeKeyboard(tester);

      await drag(tester, -700);

      expect(headerBottom(tester), lessThanOrEqualTo(0));
    });

    testWidgets('a keyboard that was never open does not end the focus', (
      tester,
    ) async {
      await pumpPage(tester);
      await focusField(tester);

      await closeKeyboard(tester);

      expect(chip(testL10n.feedSearchForMe), findsOneWidget);
    });
  });

  group('search bar', () {
    testWidgets('focusing shows the choice, which changes the hint', (
      tester,
    ) async {
      await pumpPage(tester);
      expect(chip(testL10n.feedSearchForMe), findsNothing);
      expect(field(tester).decoration?.hintText, testL10n.feedSearchHint);

      await focusField(tester);

      expect(
        tester.widget<SewlectChip>(chip(testL10n.feedSearchForMe)).selected,
        isTrue,
      );

      await tester.tap(chip(testL10n.feedSearchForSomeoneElse));
      await tester.pumpAndSettle();

      expect(
        field(tester).decoration?.hintText,
        testL10n.feedSearchHintSomeoneElse,
      );
    });

    testWidgets('back closes the focused idle bar', (tester) async {
      await pumpPage(tester);
      await focusField(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(chip(testL10n.feedSearchForMe), findsNothing);
    });

    testWidgets('an empty field cannot be sent', (tester) async {
      final repository = FakeFeedSearchRepository();
      await pumpPage(tester, search: repository);
      await focusField(tester);

      await send(tester, '   ');

      expect(repository.calls, isEmpty);
      expect(chip(testL10n.feedSearchForMe), findsOneWidget);
    });

    testWidgets('the choice is sent with the trimmed prompt', (tester) async {
      final repository = FakeFeedSearchRepository.found([testOutfit('x')]);
      await pumpPage(tester, search: repository);
      await focusField(tester);
      await tester.tap(chip(testL10n.feedSearchForSomeoneElse));
      await tester.pump();

      await send(tester, '  a dress for my sister  ');
      await tester.pumpAndSettle();

      expect(repository.calls, [('a dress for my sister', true)]);
      expect(find.text(testL10n.feedSearchForSomeoneElse), findsOneWidget);
    });

    testWidgets('the reset button appears only with a prompt', (tester) async {
      await pumpPage(tester);
      expect(resetButton(), findsNothing);
      await focusField(tester);
      await tester.enterText(find.byType(TextField), 'jeans');
      await tester.pump();
      expect(resetButton(), findsNothing);

      await send(tester);
      await tester.pumpAndSettle();

      expect(resetButton(), findsOneWidget);
      expect(field(tester).controller?.text, prompt);
    });

    testWidgets('an unsent edit on results is dropped on blur', (tester) async {
      await pumpPage(tester);
      await searchAndSettle(tester);
      await focusField(tester);
      await tester.enterText(find.byType(TextField), 'something else');

      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();

      expect(field(tester).controller?.text, prompt);
    });
  });

  group('brand title', () {
    Finder title() => find.descendant(
      of: find.byType(FeedHeader),
      matching: find.text(testL10n.feedTitle),
    );

    testWidgets('is hidden while searching, and back after reset', (
      tester,
    ) async {
      await pumpPage(tester, search: FakeFeedSearchRepository.pending());
      expect(title(), findsOneWidget);
      await focusField(tester);
      expect(title(), findsOneWidget);

      await send(tester);
      expect(title(), findsNothing);

      await tester.tap(resetButton());
      await tester.pumpAndSettle();
      expect(title(), findsOneWidget);
    });

    testWidgets('is hidden on results', (tester) async {
      await pumpPage(tester);

      await searchAndSettle(tester);

      expect(title(), findsNothing);
    });

    testWidgets('is hidden on an error', (tester) async {
      await pumpPage(
        tester,
        search: FakeFeedSearchRepository(
          (_, {required forSomeoneElse}) async =>
              throw const AppFailure.network(),
        ),
      );

      await searchAndSettle(tester);

      expect(find.text(testL10n.feedSearchFailed), findsOneWidget);
      expect(title(), findsNothing);
    });
  });

  group('searching', () {
    testWidgets('shows the stages, and reset returns to the feed', (
      tester,
    ) async {
      await pumpPage(tester, search: FakeFeedSearchRepository.pending());
      await focusField(tester);
      await send(tester);

      expect(find.text(testL10n.feedSearchStageReading), findsOneWidget);
      expect(find.byType(TapeProgress), findsOneWidget);
      expect(find.byType(OutfitCard), findsNothing);

      await tester.pump(FeedTuning.searchStages[1]);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(testL10n.feedSearchStageFinding), findsOneWidget);

      await tester.pump(FeedTuning.searchStages[2]);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(testL10n.feedSearchStageComposing), findsOneWidget);

      await tester.tap(resetButton());
      await tester.pumpAndSettle();

      expect(find.byType(TapeProgress), findsNothing);
      expect(find.byType(OutfitCard), findsWidgets);
    });

    testWidgets('reduced motion shows a still tape and the stage', (
      tester,
    ) async {
      await pumpPage(
        tester,
        search: FakeFeedSearchRepository.pending(),
        disableAnimations: true,
      );
      await focusField(tester);
      await send(tester);

      expect(find.text(testL10n.feedSearchStageReading), findsOneWidget);
      expect(find.byType(MeasuringTape), findsOneWidget);

      await tester.tap(resetButton());
      await tester.pumpAndSettle();
    });

    testWidgets('Android back resets', (tester) async {
      await pumpPage(tester);
      await searchAndSettle(tester);
      expect(find.text(testL10n.feedSearchOutfitCount(2)), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text(testL10n.feedSearchOutfitCount(2)), findsNothing);
      expect(resetButton(), findsNothing);
      expect(find.byType(OutfitCard), findsWidgets);
    });
  });

  group('results', () {
    testWidgets('head the cards with the count and who it is for', (
      tester,
    ) async {
      await pumpPage(tester);
      await searchAndSettle(tester);

      expect(find.text(testL10n.feedSearchOutfitCount(2)), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(FeedSearchSummary),
          matching: find.text(testL10n.feedSearchForYou),
        ),
        findsOneWidget,
      );
      expect(find.text(testL10n.feedSearchFallback), findsNothing);

      await tester.tapAt(tester.getTopLeft(find.byType(OutfitGrid).first));
      await tester.pump();

      expect(opened, ['x']);
    });

    testWidgets('a fallback adds the quiet note', (tester) async {
      await pumpPage(
        tester,
        search: FakeFeedSearchRepository.found([
          testOutfit('x'),
        ], fallback: true),
      );
      await searchAndSettle(tester);

      expect(find.text(testL10n.feedSearchFallback), findsOneWidget);
    });

    group('relaxed rules', () {
      for (final (rules, note) in [
        ({RelaxedRule.warmth}, testL10n.feedSearchRelaxedWarmth),
        ({RelaxedRule.formality}, testL10n.feedSearchRelaxedFormality),
        (
          {RelaxedRule.warmth, RelaxedRule.formality},
          testL10n.feedSearchRelaxedBoth,
        ),
      ]) {
        testWidgets('say "$note" under the count', (tester) async {
          await pumpPage(
            tester,
            search: FakeFeedSearchRepository.found([
              testOutfit('x'),
              testOutfit('y'),
            ], relaxedRules: rules),
          );
          await searchAndSettle(tester);

          expect(
            find.descendant(
              of: find.byType(FeedSearchSummary),
              matching: find.text(note),
            ),
            findsOneWidget,
          );
          expect(find.text(testL10n.feedSearchFallback), findsNothing);
        });
      }

      testWidgets('are not mentioned when nothing was relaxed', (tester) async {
        await pumpPage(tester);
        await searchAndSettle(tester);

        for (final note in [
          testL10n.feedSearchRelaxedWarmth,
          testL10n.feedSearchRelaxedFormality,
          testL10n.feedSearchRelaxedBoth,
        ]) {
          expect(find.text(note), findsNothing);
        }
      });

      testWidgets('come before the fallback line, and both can show', (
        tester,
      ) async {
        await pumpPage(
          tester,
          search: FakeFeedSearchRepository.found(
            [testOutfit('x')],
            fallback: true,
            relaxedRules: {RelaxedRule.formality},
          ),
        );
        await searchAndSettle(tester);

        expect(
          tester.getTopLeft(find.text(testL10n.feedSearchRelaxedFormality)).dy,
          lessThan(
            tester.getTopLeft(find.text(testL10n.feedSearchFallback)).dy,
          ),
        );
      });
    });

    testWidgets('reset restores the feed where it was, without a reload', (
      tester,
    ) async {
      await pumpPage(tester);
      await drag(tester, -900);
      await drag(tester, 40);
      final before = offsetOf(tester);

      await searchAndSettle(tester);
      expect(offsetOf(tester), 0);

      await tester.tap(resetButton());
      await tester.pumpAndSettle();

      expect(offsetOf(tester), moreOrLessEquals(before, epsilon: 0.5));
      // The first page, and the one ask for more that found the end. The
      // reset itself asked for nothing.
      expect(feed.cursors, [null, null]);
    });

    testWidgets('no outfits says so and offers the way back', (tester) async {
      await pumpPage(tester, search: FakeFeedSearchRepository());
      await searchAndSettle(tester);

      expect(find.text(testL10n.feedSearchNoMatches), findsOneWidget);
      expect(find.text(testL10n.failureRetry), findsNothing);

      await tester.tap(find.text(testL10n.feedSearchBackToFeed));
      await tester.pumpAndSettle();

      expect(find.byType(OutfitCard), findsWidgets);
    });

    testWidgets('the hourly limit offers only the way back', (tester) async {
      await pumpPage(
        tester,
        search: FakeFeedSearchRepository(
          (_, {required forSomeoneElse}) async =>
              throw const AppFailure.rateLimited(message: 'Server text'),
        ),
      );
      await searchAndSettle(tester);

      expect(find.text(testL10n.feedSearchRateLimited), findsOneWidget);
      expect(find.text(testL10n.feedSearchBackToFeed), findsOneWidget);
      expect(find.text(testL10n.failureRetry), findsNothing);
      expect(find.text('Server text'), findsNothing);
    });

    testWidgets('a failure retries the same search', (tester) async {
      var failing = true;
      final repository = FakeFeedSearchRepository((
        _, {
        required forSomeoneElse,
      }) async {
        if (failing) {
          throw const AppFailure.upstream(message: 'Server text');
        }
        return FeedSearchResult(outfits: [testOutfit('x')], fallback: false);
      });
      await pumpPage(tester, search: repository);
      await searchAndSettle(tester);

      expect(find.text(testL10n.feedSearchFailed), findsOneWidget);
      expect(find.text(testL10n.feedSearchBackToFeed), findsOneWidget);
      expect(find.text('Server text'), findsNothing);

      failing = false;
      await tester.tap(find.text(testL10n.failureRetry));
      await settleAssets(tester, animating: true);
      await tester.pumpAndSettle();

      expect(repository.calls, [(prompt, false), (prompt, false)]);
      expect(find.byType(OutfitCard), findsOneWidget);
    });
  });

  group('goldens', () {
    testWidgets('the header back over the cards', tags: goldenTag, (
      tester,
    ) async {
      tester.view.padding = const FakeViewPadding(top: 48);
      await pumpPage(tester);
      await drag(tester, -700);
      await drag(tester, 120);
      await settleAssets(tester);

      await expectScreenGolden('feed_header_returned');
    });

    testWidgets('the focused bar with the choice', tags: goldenTag, (
      tester,
    ) async {
      await pumpPage(tester, disableAnimations: true);
      await focusField(tester);
      await settleAssets(tester);

      await expectScreenGolden('feed_search_focused');
    });

    testWidgets('searching, second stage', tags: goldenTag, (tester) async {
      await pumpPage(tester, search: FakeFeedSearchRepository.pending());
      await focusField(tester);
      await send(tester);
      await tester.pump(FeedTuning.searchStages[1]);
      await tester.pump();
      await tester.pump(const Duration(seconds: 4));
      await settleAssets(tester, animating: true);

      await expectScreenGolden('feed_search_searching');

      await tester.pump(FeedTuning.searchStages[2]);
    });

    testWidgets('results with the formality note', tags: goldenTag, (
      tester,
    ) async {
      await pumpPage(
        tester,
        search: FakeFeedSearchRepository.found(
          [testOutfit('x'), testOutfit('y')],
          relaxedRules: {RelaxedRule.formality},
        ),
        disableAnimations: true,
      );
      await searchAndSettle(tester);

      await expectScreenGolden('feed_search_relaxed_formality');
    });

    for (final (name, fallback) in [
      ('feed_search_results', false),
      ('feed_search_fallback', true),
    ]) {
      testWidgets('results, fallback $fallback', tags: goldenTag, (
        tester,
      ) async {
        await pumpPage(
          tester,
          search: FakeFeedSearchRepository.found([
            testOutfit('x'),
            testOutfit('y'),
          ], fallback: fallback),
          disableAnimations: true,
        );
        await searchAndSettle(tester);

        await expectScreenGolden(name);
      });
    }

    testWidgets('a failed search', tags: goldenTag, (tester) async {
      await pumpPage(
        tester,
        search: FakeFeedSearchRepository(
          (_, {required forSomeoneElse}) async =>
              throw const AppFailure.network(),
        ),
        disableAnimations: true,
      );
      await searchAndSettle(tester);

      await expectScreenGolden('feed_search_error');
    });
  });
}
