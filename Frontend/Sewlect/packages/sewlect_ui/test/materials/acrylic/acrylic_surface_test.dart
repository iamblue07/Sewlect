import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  testWidgets('acrylic on a rounded rectangle', tags: goldenTag, (
    tester,
  ) async {
    const text = SewlectTextStyles();
    const colors = SewlectColors();
    await pumpGolden(
      tester,
      Center(
        child: SizedBox(
          width: 140,
          height: 96,
          child: AcrylicSurface(
            outline: RoundedRectOutline(const SewlectRadii().chip),
            child: Center(
              child: Text(
                '€119',
                style: text.headline.copyWith(color: colors.white),
              ),
            ),
          ),
        ),
      ),
      size: const Size(200, 150),
    );
    await expectGolden('acrylic_surface');
  });
}
