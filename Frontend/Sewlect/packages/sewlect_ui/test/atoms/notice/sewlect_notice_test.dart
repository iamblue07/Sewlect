import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  testWidgets('ink text in an azure outline', tags: goldenTag, (tester) async {
    await pumpGolden(
      tester,
      const Padding(
        padding: EdgeInsets.all(16),
        child: Align(
          alignment: Alignment.topLeft,
          child: SewlectNotice(
            message: "That email and password don't match. Try again.",
          ),
        ),
      ),
      size: const Size(360, 80),
    );
    await expectGolden('notice');
  });

  testWidgets('shows its message', (tester) async {
    await tester.pumpWidget(
      sewlectTestApp(const SewlectNotice(message: 'Check the details.')),
    );

    expect(find.text('Check the details.'), findsOneWidget);
  });
}
