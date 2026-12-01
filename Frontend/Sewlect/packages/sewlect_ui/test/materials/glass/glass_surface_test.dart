import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  const colors = SewlectColors();
  const text = SewlectTextStyles();

  Widget scene() => Stack(
    children: [
      Positioned.fill(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var row = 0; row < 6; row++) ...[
                Container(
                  height: 18,
                  color: row.isEven ? colors.azure : colors.deepBlue,
                ),
                Text('Look 0427 · 4 pieces · €119', style: text.titleSmall),
              ],
            ],
          ),
        ),
      ),
      Positioned(
        left: 24,
        right: 24,
        top: 40,
        height: 96,
        child: GlassSurface(
          tier: GlassTier.floating,
          radius: const SewlectRadii().panel,
          child: Center(child: Text('Floating', style: text.title)),
        ),
      ),
      Positioned(
        left: 24,
        right: 24,
        top: 170,
        height: 96,
        child: GlassSurface(
          child: Center(child: Text('Resting', style: text.title)),
        ),
      ),
    ],
  );

  testWidgets('both tiers with blur on', tags: goldenTag, (tester) async {
    await pumpGolden(tester, scene(), size: const Size(360, 300));
    await expectGolden('glass_blur_on');
  });

  testWidgets('both tiers with blur off', tags: goldenTag, (tester) async {
    await pumpGolden(
      tester,
      scene(),
      size: const Size(360, 300),
      blurEnabled: false,
    );
    await expectGolden('glass_blur_off');
  });

  testWidgets('only the floating tier blurs, and only with blur on', (
    tester,
  ) async {
    await tester.pumpWidget(sewlectTestApp(scene()));
    expect(find.byType(BackdropFilter), findsOneWidget);

    await tester.pumpWidget(sewlectTestApp(scene(), blurEnabled: false));
    await tester.pumpAndSettle();
    expect(find.byType(BackdropFilter), findsNothing);
  });
}
