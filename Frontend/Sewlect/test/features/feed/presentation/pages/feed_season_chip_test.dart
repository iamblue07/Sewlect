import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/error/app_failure_messages.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/features/feed/feed.dart';
import 'package:sewlect/features/feed/presentation/widgets/outfit_card.dart';
import 'package:sewlect/features/profile/profile.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_feed_repository.dart';
import '../../../../helpers/fake_profile_repository.dart';
import '../../../../helpers/outfit_fixtures.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  late FakeProfileRepository profiles;
  late FakeFeedRepository feed;

  setUp(() {
    profiles = FakeProfileRepository();
    feed = FakeFeedRepository(
      (_) async => FeedBatch(items: [testFeedItem('a'), testFeedItem('b')]),
    );
  });

  /// How many times the feed asked for its first page.
  int fronts() => feed.cursors.where((cursor) => cursor == null).length;

  Future<ProviderContainer> pumpFeed(
    WidgetTester tester, {
    double width = 411,
    double textScale = 1,
  }) async {
    tester.view
      ..physicalSize = Size(width, 844) * goldenPixelRatio
      ..devicePixelRatio = goldenPixelRatio;
    addTearDown(tester.view.reset);
    final container = await testContainer(feed: feed, profile: profiles);
    await tester.runAsync(
      () => container
          .read(sessionControllerProvider.notifier)
          .establish(storedPair),
    );
    await tester.pumpWidget(
      pageHarness(
        container,
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: Material(
              type: MaterialType.transparency,
              child: FeedPage(
                onOpenOutfit: (_) {},
                seasonAction: const SeasonToggleChip(),
                // The real app gives the avatar too; the header must fit it.
                accountAction: const SewlectAvatar(
                  name: 'Daniel',
                  semanticLabel: 'Profile',
                  size: SewlectAvatarSize.small,
                ),
              ),
            ),
          ),
        ),
        disableAnimations: true,
      ),
    );
    await settleAssets(tester);
    return container;
  }

  Finder chip() => find.widgetWithText(SewlectChip, testL10n.seasonChipLabel);

  bool selected(WidgetTester tester) =>
      tester.widget<SewlectChip>(chip()).selected;

  group('the season chip in the header', () {
    testWidgets('shows on, from the profile', (tester) async {
      await pumpFeed(tester);

      expect(chip(), findsOneWidget);
      expect(selected(tester), isTrue);
    });

    testWidgets('shows off when the profile says so', (tester) async {
      profiles.profile = profiles.profile.copyWith(matchCurrentSeason: false);

      await pumpFeed(tester);

      expect(selected(tester), isFalse);
    });

    testWidgets('is not there while the profile is unknown', (tester) async {
      tester.view
        ..physicalSize = phoneSize * goldenPixelRatio
        ..devicePixelRatio = goldenPixelRatio;
      addTearDown(tester.view.reset);
      final container = await testContainer(feed: feed, profile: profiles);
      await tester.pumpWidget(
        pageHarness(
          container,
          Material(
            type: MaterialType.transparency,
            child: FeedPage(
              onOpenOutfit: (_) {},
              seasonAction: const SeasonToggleChip(),
            ),
          ),
        ),
      );
      await settleAssets(tester);

      expect(chip(), findsNothing);
    });

    testWidgets('turning it off starts the feed again and says so', (
      tester,
    ) async {
      await pumpFeed(tester);
      final before = fronts();

      await tester.tap(chip());
      await settleAssets(tester);

      expect(profiles.calls.last, ('season', false));
      expect(selected(tester), isFalse);
      expect(fronts(), greaterThan(before));
      expect(find.text(testL10n.seasonToastOff), findsOneWidget);
      expect(find.byType(OutfitCard), findsNWidgets(2));
    });

    testWidgets('turning it on says that instead', (tester) async {
      profiles.profile = profiles.profile.copyWith(matchCurrentSeason: false);
      await pumpFeed(tester);

      await tester.tap(chip());
      await settleAssets(tester);

      expect(selected(tester), isTrue);
      expect(find.text(testL10n.seasonToastOn), findsOneWidget);
    });

    testWidgets('a saved change that kept the feed does not reload it', (
      tester,
    ) async {
      profiles.seasonClearsFeed = false;
      await pumpFeed(tester);
      final before = fronts();

      await tester.tap(chip());
      await settleAssets(tester);

      expect(fronts(), before);
      expect(selected(tester), isFalse);
      expect(find.text(testL10n.seasonToastSaved), findsOneWidget);
    });

    testWidgets('a refusal puts the chip back and shows the failure', (
      tester,
    ) async {
      profiles.failWith = (call) =>
          call is (String, bool) ? const AppFailure.network() : null;
      await pumpFeed(tester);
      final before = fronts();

      await tester.tap(chip());
      await settleAssets(tester);

      expect(selected(tester), isTrue);
      expect(fronts(), before);
      expect(
        find.text(const AppFailure.network().userMessage(testL10n)),
        findsOneWidget,
      );
    });

    testWidgets('is one switch for a screen reader, without a doubled state', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpFeed(tester);

      final node = tester.getSemantics(chip());

      expect(node.getSemanticsData().label, testL10n.seasonChipSemantics);
      expect(
        node.getSemanticsData().label,
        isNot(contains(testL10n.seasonChipLabel)),
      );
      expect(node, isSemantics(hasToggledState: true, isToggled: true));
      semantics.dispose();
    });

    for (final (width, scale) in [
      (320.0, 1.0),
      (360.0, 1.0),
      (411.0, 1.0),
      (360.0, 1.5),
      (360.0, 2.0),
    ]) {
      testWidgets('the header fits at $width dp and text $scale', (
        tester,
      ) async {
        await pumpFeed(tester, width: width, textScale: scale);

        expect(tester.takeException(), isNull);
        expect(find.text(testL10n.feedTitle), findsOneWidget);
        expect(chip(), findsOneWidget);
        final gutter = const SewlectSpacing().screenGutter;
        expect(
          tester.getTopLeft(chip()).dx,
          greaterThanOrEqualTo(gutter - 0.5),
        );
        expect(
          tester.getTopRight(chip()).dx,
          lessThanOrEqualTo(width - gutter + 0.5),
        );
      });
    }

    testWidgets('the title and the switch share a line under the brand', (
      tester,
    ) async {
      await pumpFeed(tester);

      final title = tester.getRect(find.text(testL10n.feedTitle));
      final brand = tester.getRect(find.byType(SewlectWordmark));
      expect(tester.getRect(chip()).center.dy, closeTo(title.center.dy, 2));
      expect(title.top, greaterThan(brand.bottom));
      // The switch hangs from the right edge, under the avatar.
      final avatar = tester.getRect(find.byType(SewlectAvatar));
      expect(tester.getRect(chip()).right, closeTo(avatar.right, 0.5));
    });

    for (final (name, width, on) in [
      ('feed_season_on_411', 411.0, true),
      ('feed_season_off_411', 411.0, false),
      ('feed_season_on_360', 360.0, true),
      ('feed_season_off_360', 360.0, false),
    ]) {
      testWidgets('golden: $name', tags: goldenTag, (tester) async {
        profiles.profile = profiles.profile.copyWith(matchCurrentSeason: on);
        await pumpFeed(tester, width: width);

        await expectScreenGolden(name);
      });
    }
  });
}
