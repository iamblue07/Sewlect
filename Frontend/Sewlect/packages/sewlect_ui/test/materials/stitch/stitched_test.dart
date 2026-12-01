import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  const colors = SewlectColors();
  const radii = SewlectRadii();
  const gradients = SewlectGradients();

  Widget tile({required double progress, required bool onGradient}) => SizedBox(
    width: 100,
    height: 72,
    child: Stitched(
      radius: radii.tile,
      progress: progress,
      onGradient: onGradient,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: onGradient ? null : colors.white,
          gradient: onGradient ? gradients.action : null,
          borderRadius: BorderRadius.circular(radii.tile),
        ),
      ),
    ),
  );

  testWidgets(
    'progress 0, 0.5 and 1 on light and on gradient',
    tags: goldenTag,
    (tester) async {
      await pumpGolden(
        tester,
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              for (final onGradient in [false, true]) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final progress in [0.0, 0.5, 1.0])
                      tile(progress: progress, onGradient: onGradient),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ],
          ),
        ),
        size: const Size(360, 210),
      );
      await expectGolden('stitch_progress');
    },
  );
}
