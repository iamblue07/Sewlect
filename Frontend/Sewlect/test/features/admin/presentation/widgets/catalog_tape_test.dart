import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/features/admin/presentation/widgets/catalog_health_card.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_admin.dart';

void main() {
  group('widths', () {
    test('are in proportion to the counts', () {
      expect(CatalogTape.widthsFor([50, 30, 20], 300), [150, 90, 60]);
    });

    test('keep a small part visible and fill the tape exactly', () {
      final widths = CatalogTape.widthsFor([43500, 320, 180], 300);

      expect(widths[1], CatalogTape.minPartWidth);
      expect(widths[2], CatalogTape.minPartWidth);
      expect(widths[0], 300 - 2 * CatalogTape.minPartWidth);
    });

    test('give nothing to an empty part', () {
      expect(CatalogTape.widthsFor([10, 0, 0], 300), [300, 0, 0]);
      expect(CatalogTape.widthsFor([0, 0, 0], 300), [0, 0, 0]);
    });
  });

  testWidgets("every counted part is painted at the tape's height", (
    tester,
  ) async {
    final container = await testContainer();
    await tester.pumpWidget(
      pageHarness(
        container,
        Center(
          child: SizedBox(
            width: 300,
            child: CatalogTape(catalog: testOverview().catalog),
          ),
        ),
        disableAnimations: true,
      ),
    );

    for (var i = 0; i < 3; i++) {
      final size = tester.getSize(find.byKey(ValueKey('catalog-part-$i')));
      expect(size.width, greaterThanOrEqualTo(CatalogTape.minPartWidth));
      expect(size.height, greaterThan(20));
    }
  });
}
