import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../helpers/golden_harness.dart';

void main() {
  testWidgets(
    'every variant at 20, 32, 64 and 128 px, the 20 px one at detail level',
    tags: goldenTag,
    (tester) async {
      await pumpGolden(
        tester,
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              for (final size in [128.0, 64.0, 32.0, 20.0]) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (final variant in SewlectMarkVariant.values)
                      SewlectMark(size: size, variant: variant),
                    SewlectMark.monochrome(
                      size: size,
                      color: const Color(0xFF0A2A80),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
        size: const Size(600, 340),
      );
      await expectGolden('mark_variants');
    },
  );

  testWidgets('at 1024 px', tags: goldenTag, (tester) async {
    await pumpGolden(
      tester,
      const Center(child: SewlectMark(size: 1024)),
      size: const Size(1024, 1024),
    );
    await expectGolden('mark_1024');
  });

  testWidgets(
    'the glint at its ends is the still mark, and mid-way is lit',
    tags: goldenTag,
    (tester) async {
      Future<void> pumpMark(Animation<double>? glint) => pumpGolden(
        tester,
        Center(child: SewlectMark(size: 160, glint: glint)),
        size: const Size(240, 240),
      );

      await pumpMark(null);
      await expectGolden('mark_still');
      await pumpMark(const AlwaysStoppedAnimation(0));
      await expectGolden('mark_still');
      await pumpMark(const AlwaysStoppedAnimation(1));
      await expectGolden('mark_still');
      await pumpMark(const AlwaysStoppedAnimation(0.5));
      await expectGolden('mark_glint_mid');
    },
  );

  testWidgets('has the brand name as its label', (tester) async {
    await tester.pumpWidget(
      sewlectTestApp(const Center(child: SewlectMark(size: 48))),
    );
    expect(find.bySemanticsLabel('Sewlect'), findsOneWidget);
  });
}
