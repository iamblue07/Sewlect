import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  group('format', () {
    test('whole amounts show no decimals', () {
      expect(SewlectPrice.format(119), '€119');
      expect(SewlectPrice.format(119.0), '€119');
    });

    test('other amounts show two decimals', () {
      expect(SewlectPrice.format(24.5), '€24.50');
      expect(SewlectPrice.format(9.99), '€9.99');
    });

    test('zero is a whole amount', () {
      expect(SewlectPrice.format(0), '€0');
    });
  });

  testWidgets('sizes and tones', tags: goldenTag, (tester) async {
    const gradients = SewlectGradients();
    await pumpGolden(
      tester,
      Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SewlectPrice(119, size: SewlectPriceSize.large),
            const SewlectPrice(24.5, tone: SewlectPriceTone.accent),
            const SewlectPrice(15, size: SewlectPriceSize.small),
            const SizedBox(height: 8),
            DecoratedBox(
              decoration: BoxDecoration(gradient: gradients.acrylic),
              child: const Padding(
                padding: EdgeInsets.all(8),
                child: SewlectPrice(
                  1110,
                  size: SewlectPriceSize.large,
                  tone: SewlectPriceTone.onGradient,
                ),
              ),
            ),
          ],
        ),
      ),
      size: const Size(200, 170),
    );
    await expectGolden('price');
  });
}
