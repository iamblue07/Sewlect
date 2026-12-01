import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  Widget bars() => const Padding(
    padding: EdgeInsets.all(16),
    child: Column(
      children: [
        SewlectProgressBar(value: 0, semanticLabel: 'Empty'),
        SizedBox(height: 14),
        SewlectProgressBar(value: 0.4, semanticLabel: 'Forty percent'),
        SizedBox(height: 14),
        SewlectProgressBar(value: 1, semanticLabel: 'Done'),
        SizedBox(height: 14),
        SewlectProgressBar(value: null, semanticLabel: 'Loading'),
      ],
    ),
  );

  testWidgets('bars at a fixed time', tags: goldenTag, (tester) async {
    await pumpGolden(
      tester,
      bars(),
      size: const Size(360, 100),
      animating: true,
    );
    await tester.pump(const Duration(milliseconds: 350));
    await expectGolden('progress_bar');
  });

  testWidgets('indeterminate stays still under reduced motion', (tester) async {
    await tester.pumpWidget(sewlectTestApp(bars(), disableAnimations: true));
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
