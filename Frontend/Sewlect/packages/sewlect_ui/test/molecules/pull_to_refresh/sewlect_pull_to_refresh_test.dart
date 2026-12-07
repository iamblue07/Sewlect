import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  const spec = TapeSpec();

  Widget tapeAt(double pull) => Align(
    alignment: Alignment.topCenter,
    child: SizedBox(height: 160, child: PullTape(pull: pull)),
  );

  for (final (name, pull) in [
    ('at_rest', 0.0),
    ('mid_pull', spec.pullThreshold / 2),
    ('past_threshold', spec.pullThreshold + 20),
  ]) {
    testWidgets('the tape $name', tags: goldenTag, (tester) async {
      await pumpGolden(
        tester,
        tapeAt(pull),
        size: const Size(160, 180),
        disableAnimations: true,
      );
      await expectGolden('pull_tape_$name');
    });
  }

  Widget list({
    required VoidCallback onRefresh,
    bool enabled = true,
    bool disableAnimations = false,
  }) => sewlectTestApp(
    SewlectPullToRefresh(
      onRefresh: onRefresh,
      enabled: enabled,
      child: ListView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        children: [
          for (var index = 0; index < 20; index++)
            SizedBox(height: 60, child: Text('Row $index')),
        ],
      ),
    ),
    disableAnimations: disableAnimations,
  );

  Future<void> pullAndLetGo(WidgetTester tester, double distance) async {
    final gesture = await tester.startGesture(const Offset(200, 200));
    await gesture.moveBy(Offset(0, distance));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
  }

  testWidgets('letting go past the threshold refreshes once', (tester) async {
    var refreshes = 0;
    await tester.pumpWidget(list(onRefresh: () => refreshes++));

    await pullAndLetGo(tester, 700);

    expect(refreshes, 1);
  });

  testWidgets('letting go before the threshold does nothing', (tester) async {
    var refreshes = 0;
    await tester.pumpWidget(list(onRefresh: () => refreshes++));

    await pullAndLetGo(tester, 30);

    expect(refreshes, 0);
  });

  testWidgets('a disabled pull never refreshes or draws the tape', (
    tester,
  ) async {
    var refreshes = 0;
    await tester.pumpWidget(list(onRefresh: () => refreshes++, enabled: false));

    final gesture = await tester.startGesture(const Offset(200, 200));
    await gesture.moveBy(const Offset(0, 700));
    await tester.pump();
    expect(find.byType(MeasuringTape), findsNothing);
    await gesture.up();
    await tester.pumpAndSettle();

    expect(refreshes, 0);
  });

  testWidgets('the pin lands only past the threshold', (tester) async {
    await tester.pumpWidget(list(onRefresh: () {}));

    final gesture = await tester.startGesture(const Offset(200, 200));
    await gesture.moveBy(const Offset(0, 40));
    await tester.pump();
    expect(find.byType(MeasuringTape), findsOneWidget);
    expect(find.byType(Pin), findsNothing);

    await gesture.moveBy(const Offset(0, 700));
    await tester.pump();
    expect(find.byType(Pin), findsOneWidget);

    await gesture.up();
    await tester.pumpAndSettle();
  });
}
