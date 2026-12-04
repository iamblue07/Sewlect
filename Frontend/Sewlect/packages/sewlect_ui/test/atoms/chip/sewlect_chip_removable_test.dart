import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  testWidgets('a removable chip calls back and is announced by its label', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var removed = 0;
    await tester.pumpWidget(
      sewlectTestApp(
        Align(
          alignment: Alignment.topLeft,
          child: SewlectChip.removable(
            label: '“Darker”',
            semanticLabel: 'Clear refinement: Darker',
            onPressed: () => removed++,
          ),
        ),
        disableAnimations: true,
      ),
    );

    expect(find.bySemanticsLabel('Clear refinement: Darker'), findsOneWidget);
    expect(find.bySemanticsLabel('“Darker”'), findsNothing);

    await tester.tap(find.text('“Darker”'));

    expect(removed, 1);
    semantics.dispose();
  });

  testWidgets('a long label is ellipsised inside a bounded width', (
    tester,
  ) async {
    await tester.pumpWidget(
      sewlectTestApp(
        Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 120),
            child: SewlectChip.removable(
              label: 'a very long description of a piece',
              semanticLabel: 'Clear',
              onPressed: () {},
            ),
          ),
        ),
        disableAnimations: true,
      ),
    );

    expect(
      tester.getSize(find.byType(SewlectChip)).width,
      lessThanOrEqualTo(120),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('the removable chip', tags: goldenTag, (tester) async {
    await pumpGolden(
      tester,
      Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SewlectChip.removable(
              label: '“Darker”',
              semanticLabel: 'Clear',
              onPressed: () {},
            ),
            const SizedBox(width: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 110),
              child: SewlectChip.removable(
                label: 'something in navy with a long tail',
                semanticLabel: 'Clear',
                onPressed: () {},
              ),
            ),
          ],
        ),
      ),
      size: const Size(280, 70),
      disableAnimations: true,
    );

    await expectGolden('chip_removable');
  });
}
