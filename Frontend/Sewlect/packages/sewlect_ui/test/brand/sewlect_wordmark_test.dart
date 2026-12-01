import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../helpers/golden_harness.dart';

void main() {
  testWidgets('wordmark at app-bar and sign-in sizes', tags: goldenTag, (
    tester,
  ) async {
    await pumpGolden(
      tester,
      const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SewlectWordmark(),
            SizedBox(height: 16),
            SewlectWordmark(size: 34),
            SizedBox(height: 16),
            Row(
              children: [
                SewlectMark(size: 40),
                SizedBox(width: 12),
                SewlectWordmark(size: 26),
              ],
            ),
          ],
        ),
      ),
      size: const Size(300, 190),
    );
    await expectGolden('wordmark');
  });
}
