import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  testWidgets('step 3 of 5', tags: goldenTag, (tester) async {
    await pumpGolden(
      tester,
      const Padding(
        padding: EdgeInsets.all(16),
        child: SewlectStepProgress(
          total: 5,
          completed: 3,
          semanticLabel: 'Step 3 of 5',
        ),
      ),
      size: const Size(360, 40),
    );
    await expectGolden('step_progress');
  });

  testWidgets('announced through the caller label', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      sewlectTestApp(
        const SewlectStepProgress(
          total: 5,
          completed: 3,
          semanticLabel: 'Step 3 of 5',
        ),
      ),
    );
    expect(find.bySemanticsLabel('Step 3 of 5'), findsOneWidget);
    semantics.dispose();
  });
}
