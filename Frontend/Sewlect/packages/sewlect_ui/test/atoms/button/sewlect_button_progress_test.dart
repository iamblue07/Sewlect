import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  testWidgets('shows its label and fill and stays tappable', tags: goldenTag, (
    tester,
  ) async {
    var presses = 0;
    await pumpGolden(
      tester,
      Center(
        child: SizedBox(
          width: 220,
          child: SewlectButton.progress(
            label: 'Rendering · 42 %',
            value: 0.42,
            onPressed: () => presses++,
            expand: true,
          ),
        ),
      ),
      size: const Size(260, 100),
      disableAnimations: true,
    );

    await expectGolden('button_progress');
    await tester.tap(find.text('Rendering · 42 %'));
    await tester.pumpAndSettle();

    expect(presses, 1);
  });
}
