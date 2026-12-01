import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../helpers/golden_harness.dart';

void main() {
  testWidgets('three variants at large and minimum size', tags: goldenTag, (
    tester,
  ) async {
    await pumpGolden(
      tester,
      Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            for (final size in [96.0, 36.0, 20.0]) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (final variant in SewlectMarkVariant.values)
                    SewlectMark(size: size, variant: variant),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ],
        ),
      ),
      size: const Size(360, 240),
    );
    await expectGolden('mark_variants');
  });

  testWidgets('has the brand name as its label', (tester) async {
    await tester.pumpWidget(
      sewlectTestApp(const Center(child: SewlectMark(size: 48))),
    );
    expect(find.bySemanticsLabel('Sewlect'), findsOneWidget);
  });
}
