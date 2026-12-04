import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  Widget tape(double value, {bool holding = false}) => Center(
    child: SizedBox(
      width: 358,
      child: TapeProgress(
        value: value,
        caption: 'Finding pieces',
        semanticLabel: 'Searching outfits',
        holding: holding,
        travel: const Duration(seconds: 2),
      ),
    ),
  );

  double filled(WidgetTester tester) => tester
      .widget<FractionallySizedBox>(find.byType(FractionallySizedBox))
      .widthFactor!;

  testWidgets('the tape fills toward the value and stops there', (
    tester,
  ) async {
    await tester.pumpWidget(sewlectTestApp(tape(0.5)));
    expect(filled(tester), 0);

    await tester.pump(const Duration(seconds: 1));
    expect(filled(tester), inExclusiveRange(0, 0.5));

    await tester.pump(const Duration(seconds: 5));
    expect(filled(tester), 0.5);
  });

  testWidgets('a new value continues from where the tape is', (tester) async {
    await tester.pumpWidget(sewlectTestApp(tape(0.3)));
    await tester.pump(const Duration(seconds: 3));

    await tester.pumpWidget(sewlectTestApp(tape(0.9)));
    await tester.pump(const Duration(milliseconds: 100));

    expect(filled(tester), greaterThanOrEqualTo(0.3));
    await tester.pump(const Duration(seconds: 3));
    expect(filled(tester), 0.9);
  });

  testWidgets('reduced motion keeps the caption only', (tester) async {
    await tester.pumpWidget(sewlectTestApp(tape(0.5), disableAnimations: true));

    expect(find.byType(MeasuringTape), findsNothing);
    expect(find.text('Finding pieces'), findsOneWidget);
  });

  testWidgets('it announces what is happening', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(sewlectTestApp(tape(0.5), disableAnimations: true));

    final data = tester
        .getSemantics(find.bySemanticsLabel('Searching outfits'))
        .getSemanticsData();

    expect(data.value, 'Finding pieces');
    semantics.dispose();
  });

  testWidgets('golden: tape progress moving and holding', tags: goldenTag, (
    tester,
  ) async {
    await pumpGolden(
      tester,
      const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TapeProgress(
              value: 0.35,
              caption: 'Reading your description',
              semanticLabel: 'Searching outfits',
              travel: Duration.zero,
            ),
            SizedBox(height: 24),
            TapeProgress(
              value: 0.9,
              caption: 'Putting outfits together',
              semanticLabel: 'Searching outfits',
              holding: true,
              travel: Duration.zero,
            ),
          ],
        ),
      ),
      size: const Size(390, 170),
      animating: true,
    );

    await expectGolden('tape_progress');
  });
}
