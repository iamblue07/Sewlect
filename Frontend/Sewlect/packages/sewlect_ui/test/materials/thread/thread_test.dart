import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  testWidgets('tag and spine styles', tags: goldenTag, (tester) async {
    await pumpGolden(
      tester,
      const Stack(
        children: [
          Thread(from: Offset(110, 200), to: Offset(160, 70)),
          Positioned(left: 153, top: 63, child: Pin()),
          Thread(
            from: Offset(260, 40),
            to: Offset(260, 220),
            style: ThreadStyle.spine,
          ),
        ],
      ),
      size: const Size(360, 260),
    );
    await expectGolden('thread');
  });
}
