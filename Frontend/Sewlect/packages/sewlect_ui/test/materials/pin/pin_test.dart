import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  testWidgets('pin', tags: goldenTag, (tester) async {
    await pumpGolden(
      tester,
      const Center(child: Pin()),
      size: const Size(60, 60),
    );
    await expectGolden('pin');
  });

  testWidgets('pin head is 14 px', (tester) async {
    await tester.pumpWidget(sewlectTestApp(const Center(child: Pin())));
    expect(tester.getSize(find.byType(Pin)), const Size(14, 14));
  });
}
