import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  testWidgets('orb at three sizes', tags: goldenTag, (tester) async {
    await pumpGolden(
      tester,
      const Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AiOrb(size: 16),
            SizedBox(width: 20),
            AiOrb(size: 22),
            SizedBox(width: 20),
            AiOrb(size: 36),
            SizedBox(width: 20),
            AiOrb(size: 48),
          ],
        ),
      ),
      size: const Size(260, 100),
    );
    await expectGolden('ai_orb');
  });
}
