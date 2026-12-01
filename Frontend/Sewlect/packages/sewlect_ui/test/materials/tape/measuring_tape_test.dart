import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  testWidgets('horizontal and vertical with labels', tags: goldenTag, (
    tester,
  ) async {
    await pumpGolden(
      tester,
      const Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 220,
              child: MeasuringTape(
                axis: Axis.vertical,
                startLabel: '182 cm',
                endLabel: '0',
              ),
            ),
            SizedBox(width: 20),
            Expanded(
              child: Column(
                children: [
                  MeasuringTape(startLabel: 'Look 0427', endLabel: '4 pieces'),
                  SizedBox(height: 20),
                  MeasuringTape(startLabel: '0', endLabel: '150 cm'),
                  SizedBox(height: 20),
                  MeasuringTape(),
                ],
              ),
            ),
          ],
        ),
      ),
      size: const Size(360, 252),
    );
    await expectGolden('measuring_tape');
  });
}
