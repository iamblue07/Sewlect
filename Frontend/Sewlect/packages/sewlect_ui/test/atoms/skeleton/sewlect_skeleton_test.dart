import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  const text = SewlectTextStyles();
  const radii = SewlectRadii();

  Widget shapes() => Padding(
    padding: const EdgeInsets.all(16),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SewlectSkeleton.box(width: 120, height: 150, radius: radii.tile),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SewlectSkeleton.circle(size: 48),
              const SizedBox(height: 12),
              SewlectSkeleton.text(style: text.title),
              const SizedBox(height: 12),
              SewlectSkeleton.text(style: text.body, lines: 3),
            ],
          ),
        ),
      ],
    ),
  );

  testWidgets('box, circle and text lines', tags: goldenTag, (tester) async {
    await pumpGolden(
      tester,
      shapes(),
      size: const Size(360, 190),
      disableAnimations: true,
    );
    await expectGolden('skeleton');
  });

  testWidgets('the glint is half-way along the stitch', tags: goldenTag, (
    tester,
  ) async {
    await pumpGolden(
      tester,
      shapes(),
      size: const Size(360, 190),
      animating: true,
    );
    await tester.pump(const Duration(milliseconds: 800));
    await expectGolden('skeleton_glint');
  });

  testWidgets('pulses, and is still under reduced motion', (tester) async {
    await tester.pumpWidget(sewlectTestApp(shapes()));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.binding.hasScheduledFrame, isTrue);

    await tester.pumpWidget(sewlectTestApp(shapes(), disableAnimations: true));
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('is excluded from semantics', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(sewlectTestApp(shapes(), disableAnimations: true));
    expect(
      find.descendant(
        of: find.byType(SewlectSkeleton),
        matching: find.byType(ExcludeSemantics),
      ),
      findsWidgets,
    );
    semantics.dispose();
  });
}
