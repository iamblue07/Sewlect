import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/feed/feed.dart';
import 'package:sewlect/features/feed/presentation/widgets/building_feed_view.dart';
import 'package:sewlect/features/feed/presentation/widgets/outfit_card.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_feed_repository.dart';
import '../../../../helpers/fake_feed_search_repository.dart';
import '../../../../helpers/outfit_fixtures.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  late FakeFeedRepository feed;

  Future<void> pumpFeed(WidgetTester tester) async {
    usePhoneView(tester);
    feed = FakeFeedRepository.paged([
      [for (var index = 0; index < 4; index++) testFeedItem('old$index')],
    ]);
    final container = await testContainer(
      feed: feed,
      feedSearch: FakeFeedSearchRepository.found([testOutfit('x')]),
    );
    await tester.pumpWidget(
      pageHarness(
        container,
        Material(
          type: MaterialType.transparency,
          child: FeedPage(onOpenOutfit: (_) {}),
        ),
      ),
    );
    await settleAssets(tester, animating: true);
    await tester.pumpAndSettle();
  }

  Future<void> pullAndLetGo(WidgetTester tester, double distance) async {
    final gesture = await tester.startGesture(const Offset(200, 400));
    // The move that wins the drag is not scrolled, only the ones after it.
    await gesture.moveBy(const Offset(0, 40));
    await tester.pump();
    await gesture.moveBy(Offset(0, distance));
    await tester.pump();
    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('pulling past the tape threshold resets and rebuilds the feed', (
    tester,
  ) async {
    await pumpFeed(tester);
    final rebuilt = Completer<FeedBatch>();
    feed.onReset = () async => feed.handler = (_) => rebuilt.future;

    await pullAndLetGo(tester, 700);

    expect(feed.resets, 1);
    expect(find.byType(BuildingFeedView), findsOneWidget);
    expect(find.text(testL10n.feedBuildingTitle), findsOneWidget);

    rebuilt.complete(FeedBatch(items: [testFeedItem('fresh')]));
    await settleAssets(tester, animating: true);
    await tester.pumpAndSettle();

    expect(find.byType(BuildingFeedView), findsNothing);
    expect(find.byType(OutfitCard), findsOneWidget);
  });

  testWidgets('letting go before the threshold leaves the feed alone', (
    tester,
  ) async {
    await pumpFeed(tester);

    await pullAndLetGo(tester, 30);
    await tester.pumpAndSettle();

    expect(feed.resets, 0);
    expect(find.byType(BuildingFeedView), findsNothing);
    expect(find.byType(OutfitCard), findsWidgets);
  });

  testWidgets('a rate limit keeps the feed and says to try later', (
    tester,
  ) async {
    await pumpFeed(tester);
    feed.onReset = () async => throw const AppFailure.rateLimited();

    await pullAndLetGo(tester, 700);
    await tester.pump(const Duration(milliseconds: 300));

    expect(feed.resets, 1);
    expect(find.text(testL10n.failureRateLimited), findsOneWidget);
    expect(find.byType(BuildingFeedView), findsNothing);
    expect(find.byType(OutfitCard), findsWidgets);

    await tester.pump(const Duration(seconds: 10));
    await tester.pump(const Duration(seconds: 1));
  });

  final rebuild = CustomSemanticsAction(label: testL10n.feedRebuildAction);

  testWidgets('a screen reader can rebuild the feed without pulling', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpFeed(tester);
    feed.onReset = () async {};

    tester.semantics.customAction(
      find.semantics.byLabel(testL10n.feedListLabel),
      rebuild,
    );
    await settleAssets(tester, animating: true);
    await tester.pumpAndSettle();

    expect(feed.resets, 1);
    semantics.dispose();
  });

  testWidgets('searching has no pull to refresh', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpFeed(tester);
    expect(find.byType(SewlectPullToRefresh), findsOneWidget);
    expect(find.semantics.byLabel(testL10n.feedListLabel), findsOne);

    await tester.enterText(
      find.byType(TextField),
      'black jeans and white sneakers for the weekend',
    );
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await settleAssets(tester, animating: true);
    await tester.pumpAndSettle();

    expect(find.byType(SewlectPullToRefresh), findsNothing);
    expect(find.semantics.byLabel(testL10n.feedListLabel), findsNothing);
    semantics.dispose();
  });
}
