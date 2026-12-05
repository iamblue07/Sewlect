import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/features/tryon/tryon.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_tryon.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  late List<Object> events;

  final history = [
    for (var index = 0; index < 5; index++)
      testTryonSummary(
        'r$index',
        completedAt: DateTime(2026, 11, 12 - index, 10),
      ),
  ];

  Future<void> pump(
    WidgetTester tester,
    Widget page, {
    List<TryonSummary>? stored,
  }) async {
    usePhoneView(tester);
    final container = await testContainer(
      tryon: FakeTryonRepository()
        ..historyHandler = (_) async => testTryonPage(stored ?? history),
    );
    await tester.runAsync(
      () => container
          .read(sessionControllerProvider.notifier)
          .establish(storedPair),
    );
    await tester.pumpWidget(
      pageHarness(
        container,
        Material(type: MaterialType.transparency, child: page),
        disableAnimations: true,
      ),
    );
    await settleAssets(tester);
  }

  setUp(() => events = []);

  Widget grid() => TryonHistoryPage(
    onBack: () => events.add('back'),
    onOpen: events.add,
    onBrowseFeed: () => events.add('feed'),
  );

  Widget viewer(String id, {TryonSummary? summary}) => TryonViewerPage(
    id: id,
    summary: summary,
    onBack: () => events.add('back'),
    onViewOutfit: events.add,
    shareMessage: (outfitId, l10n) => (text: outfitId, subject: outfitId),
  );

  testWidgets('the grid opens a try-on', (tester) async {
    await pump(tester, grid());

    await tester.tap(find.byType(SewlectImageTile).first);

    expect(events, [history.first]);
  });

  testWidgets('an empty history leads to the feed', (tester) async {
    await pump(tester, grid(), stored: const []);

    expect(find.text(testL10n.tryonHistoryEmpty), findsOneWidget);
    await tester.tap(find.text(testL10n.tryonHistoryBrowse));

    expect(events, ['feed']);
  });

  testWidgets('the viewer offers the outfit', (tester) async {
    await pump(tester, viewer('r0', summary: history.first));

    await tester.tap(find.text(testL10n.tryonViewOutfit));

    expect(events, ['o1']);
  });

  testWidgets('the viewer shows the whole image', (tester) async {
    await pump(tester, viewer('r0', summary: history.first));

    final image = tester.widget<Image>(
      find.descendant(
        of: find.byType(InteractiveViewer),
        matching: find.byType(Image),
      ),
    );
    expect(image.fit, BoxFit.contain);
  });

  testWidgets('a try-on without an outfit has no link to one', (tester) async {
    await pump(
      tester,
      viewer('x', summary: testTryonSummary('x', outfitId: null)),
    );

    expect(find.text(testL10n.tryonSave), findsOneWidget);
    expect(find.text(testL10n.tryonViewOutfit), findsNothing);
  });

  testWidgets('without the summary the viewer looks it up', (tester) async {
    await pump(tester, viewer('r2'));

    expect(find.text('10 Nov 2026'), findsOneWidget);
  });

  testWidgets('an unknown try-on is not found', (tester) async {
    await pump(tester, viewer('missing'));

    expect(find.text(testL10n.tryonNotFoundTitle), findsOneWidget);
  });

  testWidgets('golden: grid', tags: goldenTag, (tester) async {
    await pump(tester, grid());

    await expectScreenGolden('tryon_history');
  });

  testWidgets('golden: viewer', tags: goldenTag, (tester) async {
    await pump(tester, viewer('r0', summary: history.first));

    await expectScreenGolden('tryon_viewer');
  });
}
