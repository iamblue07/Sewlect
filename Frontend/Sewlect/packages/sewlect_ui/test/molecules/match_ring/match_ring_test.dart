import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  const gradients = SewlectGradients();
  const colors = SewlectColors();

  Widget rings() => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(gradient: gradients.acrylic),
          child: const Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                MatchRing(percent: 0),
                MatchRing(percent: 73),
                MatchRing(percent: 100),
                MatchRing(percent: 73, size: 56),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        DecoratedBox(
          decoration: BoxDecoration(color: colors.white),
          child: const Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                MatchRing(
                  percent: 64,
                  size: 48,
                  caption: 'Colour',
                  tone: MatchRingTone.onLight,
                ),
                MatchRing(
                  percent: 91,
                  size: 48,
                  caption: 'Layers',
                  tone: MatchRingTone.onLight,
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  testWidgets('at 0, 73 and 100, on acrylic and on light', tags: goldenTag, (
    tester,
  ) async {
    await pumpGolden(
      tester,
      rings(),
      size: const Size(340, 240),
      disableAnimations: true,
    );

    await expectGolden('match_ring');
  });

  testWidgets('the number is announced, with the caption', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      sewlectTestApp(
        const Column(
          children: [
            MatchRing(percent: 73),
            MatchRing(percent: 64, caption: 'Colour'),
          ],
        ),
        disableAnimations: true,
      ),
    );

    expect(find.bySemanticsLabel('73%'), findsOneWidget);
    expect(find.bySemanticsLabel('64%, Colour'), findsOneWidget);
    expect(find.text('73'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('values outside 0 to 100 are clamped', (tester) async {
    await tester.pumpWidget(
      sewlectTestApp(
        const Column(
          children: [MatchRing(percent: 140), MatchRing(percent: -5)],
        ),
        disableAnimations: true,
      ),
    );

    expect(find.text('100'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('the fill animates in, and is still under reduced motion', (
    tester,
  ) async {
    await tester.pumpWidget(sewlectTestApp(const MatchRing(percent: 73)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.binding.hasScheduledFrame, isTrue);

    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);

    await tester.pumpWidget(
      sewlectTestApp(const MatchRing(percent: 73), disableAnimations: true),
    );
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
