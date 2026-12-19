import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/features/feed/feed.dart';
import 'package:sewlect/features/feed/presentation/state/feed_tuning.dart';
import 'package:sewlect/features/feed/presentation/widgets/building_feed_view.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_feed_repository.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  Future<void> pumpBuilding(
    WidgetTester tester, {
    bool disableAnimations = false,
  }) async {
    usePhoneView(tester);
    final container = await testContainer(
      feed: FakeFeedRepository((_) => Completer<FeedBatch>().future),
    );
    await tester.pumpWidget(
      pageHarness(
        container,
        Material(
          type: MaterialType.transparency,
          child: FeedPage(onOpenOutfit: (_) {}),
        ),
        disableAnimations: disableAnimations,
      ),
    );
    await tester.pump(FeedTuning.buildingDelay);
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(BuildingFeedView), findsOneWidget);
  }

  Finder hintOpacity() => find.ancestor(
    of: find.text(testL10n.feedBuildingHint, skipOffstage: false),
    matching: find.byType(AnimatedOpacity),
  );

  double opacity(WidgetTester tester) =>
      tester.widget<AnimatedOpacity>(hintOpacity()).opacity;

  double shown(WidgetTester tester) => tester
      .renderObject<RenderAnimatedOpacity>(
        find.descendant(
          of: hintOpacity(),
          matching: find.byType(FadeTransition),
        ),
      )
      .opacity
      .value;

  test('the bar fills in twelve seconds and the hint comes after four', () {
    expect(FeedTuning.buildingFill, const Duration(seconds: 12));
    expect(FeedTuning.buildingHint, const Duration(seconds: 4));
  });

  testWidgets('the hint is not there before four seconds', (tester) async {
    await pumpBuilding(tester);

    await tester.pump(FeedTuning.buildingHint - const Duration(seconds: 1));
    expect(opacity(tester), 0);

    await tester.pump(const Duration(milliseconds: 900));
    expect(opacity(tester), 0);
  });

  testWidgets('the hint fades in after four seconds', (tester) async {
    await pumpBuilding(tester);

    await tester.pump(FeedTuning.buildingHint);
    expect(opacity(tester), 1);

    // It fades: halfway through, it is neither gone nor fully there.
    await tester.pump(const Duration(milliseconds: 100));
    expect(shown(tester), allOf(greaterThan(0), lessThan(1)));
    await tester.pump(const Duration(seconds: 1));
    expect(shown(tester), 1);
  });

  testWidgets('the hint is a polite live region, read only once it shows', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpBuilding(tester);

    expect(find.bySemanticsLabel(testL10n.feedBuildingHint), findsNothing);

    await tester.pump(FeedTuning.buildingHint);
    await tester.pump(const Duration(seconds: 1));

    final node = tester.getSemantics(
      find.bySemanticsLabel(testL10n.feedBuildingHint),
    );
    expect(node.getSemanticsData().flagsCollection.isLiveRegion, isTrue);
    semantics.dispose();
  });

  testWidgets('reduced motion shows the hint at once, with no animation', (
    tester,
  ) async {
    await pumpBuilding(tester, disableAnimations: true);

    await tester.pump(FeedTuning.buildingHint - const Duration(seconds: 1));
    expect(opacity(tester), 0);

    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    expect(opacity(tester), 1);
    expect(shown(tester), 1);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('golden: the hint', tags: goldenTag, (tester) async {
    await pumpBuilding(tester, disableAnimations: true);
    await settleAssets(tester);
    await tester.pump(FeedTuning.buildingHint);
    await tester.pump(const Duration(milliseconds: 100));
    await settleAssets(tester);

    expect(opacity(tester), 1);
    await expectScreenGolden('feed_building_hint');
  });
}
