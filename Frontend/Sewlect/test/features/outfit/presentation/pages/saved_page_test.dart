import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/paging/paged.dart';
import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_saved_outfits_repository.dart';
import '../../../../helpers/outfit_fixtures.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  late FakeSavedOutfitsRepository repository;
  late ProviderContainer container;
  late List<Outfit> opened;
  late int browsed;

  Future<void> pumpPage(
    WidgetTester tester,
    FakeSavedOutfitsRepository fake, {
    bool animating = false,
  }) async {
    usePhoneView(tester);
    repository = fake;
    opened = [];
    browsed = 0;
    container = await testContainer(saved: fake);
    await tester.pumpWidget(
      pageHarness(
        container,
        Material(
          type: MaterialType.transparency,
          child: SavedPage(
            selected: true,
            onOpenOutfit: opened.add,
            onBrowseFeed: () => browsed++,
          ),
        ),
        disableAnimations: true,
      ),
    );
    await settleAssets(tester, animating: animating);
  }

  List<Outfit> mixed() => [
    for (final (index, roles) in [
      threePieces,
      fourPieces,
      fivePieces,
      threePieces,
    ].indexed)
      testOutfit(
        's$index',
        roles: roles,
        engagement: testEngagement.copyWith(savedByViewer: true),
        totalPrice: 182,
      ),
  ];

  Finder scrollable() => find.byType(Scrollable).hitTestable().first;

  double offset(WidgetTester tester) =>
      tester.state<ScrollableState>(scrollable()).position.pixels;

  testWidgets('shows the title, the count and the tiles', (tester) async {
    await pumpPage(tester, FakeSavedOutfitsRepository.listing(saved: mixed()));

    expect(find.text(testL10n.savedTitle), findsWidgets);
    expect(find.text(testL10n.savedCount(4)), findsOneWidget);
    expect(find.byType(SavedTile), findsNWidgets(4));
  });

  testWidgets('a tile opens its outfit', (tester) async {
    final all = mixed();
    await pumpPage(tester, FakeSavedOutfitsRepository.listing(saved: all));

    await tester.tap(find.byType(SavedTile).first);

    expect(opened, [all.first]);
  });

  testWidgets('shows skeletons on the first load', (tester) async {
    await pumpPage(
      tester,
      FakeSavedOutfitsRepository(
        savedHandler: (_, _) => Completer<Paged<Outfit>>().future,
      ),
      animating: true,
    );

    expect(find.byType(SewlectSkeleton), findsWidgets);
    expect(find.byType(SavedTile), findsNothing);
    expect(find.text(testL10n.savedCount(0)).hitTestable(), findsNothing);
  });

  testWidgets('each empty segment offers the feed', (tester) async {
    await pumpPage(tester, FakeSavedOutfitsRepository.listing());

    expect(find.text(testL10n.savedEmptyTitle), findsOneWidget);
    await tester.tap(find.text(testL10n.savedBrowseFeed));
    expect(browsed, 1);

    await tester.tap(find.text(testL10n.savedSegmentLiked));
    await settleAssets(tester);

    expect(find.text(testL10n.likedEmptyTitle), findsOneWidget);
  });

  testWidgets('a failed first load retries', (tester) async {
    var fails = true;
    await pumpPage(
      tester,
      FakeSavedOutfitsRepository(
        savedHandler: (index, size) async {
          if (fails) {
            throw const AppFailure.network();
          }
          return FakeSavedOutfitsRepository.pageOf(mixed(), index, size);
        },
      ),
    );

    fails = false;
    await tester.tap(find.text(testL10n.failureRetry));
    await settleAssets(tester);

    expect(find.byType(SavedTile), findsWidgets);
  });

  testWidgets('the next page shows busy, then retry, then appends', (
    tester,
  ) async {
    final all = savedOutfits(24);
    var next = Completer<Paged<Outfit>>();
    await pumpPage(
      tester,
      FakeSavedOutfitsRepository(
        savedHandler: (index, size) => index == 0
            ? Future.value(FakeSavedOutfitsRepository.pageOf(all, index, size))
            : next.future,
      ),
    );

    await tester.drag(scrollable(), const Offset(0, -6000));
    await tester.pump();
    await tester.pump();
    await tester.drag(scrollable(), const Offset(0, -600));
    await tester.pump();
    expect(find.byType(SewlectProgressBar), findsOneWidget);

    next.completeError(const AppFailure.network());
    await tester.pump();
    await tester.pump();
    await tester.drag(scrollable(), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.text(testL10n.savedLoadMoreFailed), findsOneWidget);

    next = Completer<Paged<Outfit>>()
      ..complete(FakeSavedOutfitsRepository.pageOf(all, 1, 20));
    await tester.tap(find.text(testL10n.failureRetry));
    await tester.pumpAndSettle();

    expect(repository.calls.last, 'saved:1:20');
    expect(find.text(testL10n.savedLoadMoreFailed), findsNothing);
  });

  testWidgets('each segment keeps its scroll position', (tester) async {
    await pumpPage(
      tester,
      FakeSavedOutfitsRepository.listing(
        saved: savedOutfits(12),
        liked: savedOutfits(12, liked: true),
      ),
    );
    await tester.drag(scrollable(), const Offset(0, -300));
    await tester.pumpAndSettle();
    final savedOffset = offset(tester);

    await tester.tap(find.text(testL10n.savedSegmentLiked));
    await settleAssets(tester);
    expect(offset(tester), 0);

    await tester.tap(find.text(testL10n.savedSegmentSaved).last);
    await tester.pumpAndSettle();

    expect(offset(tester), savedOffset);
  });

  testWidgets(
    'golden: grid with three, four and five pieces',
    tags: goldenTag,
    (tester) async {
      await pumpPage(
        tester,
        FakeSavedOutfitsRepository.listing(saved: mixed()),
      );

      await expectScreenGolden('saved_page');
    },
  );

  testWidgets('golden: empty', tags: goldenTag, (tester) async {
    await pumpPage(tester, FakeSavedOutfitsRepository.listing());

    await expectScreenGolden('saved_page_empty');
  });

  testWidgets('golden: loading', tags: goldenTag, (tester) async {
    await pumpPage(
      tester,
      FakeSavedOutfitsRepository(
        savedHandler: (_, _) => Completer<Paged<Outfit>>().future,
      ),
      animating: true,
    );

    await expectScreenGolden('saved_page_loading');
  });
}
