import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  Widget control(int selected, {ValueChanged<int>? onChanged}) => Padding(
    padding: const EdgeInsets.all(16),
    child: SewlectSegmentedControl(
      segments: const ['Pieces', 'On you'],
      selectedIndex: selected,
      onChanged: onChanged ?? (_) {},
    ),
  );

  for (final selected in [0, 1]) {
    testWidgets('segment $selected selected', tags: goldenTag, (tester) async {
      await pumpGolden(
        tester,
        Column(children: [control(selected)]),
        size: const Size(360, 80),
      );
      await expectGolden('segmented_control_$selected');
    });
  }

  testWidgets('selecting a segment reports it and slides the thumb', (
    tester,
  ) async {
    final selections = <int>[];
    var selected = 0;
    await tester.pumpWidget(
      sewlectTestApp(
        StatefulBuilder(
          builder: (context, setState) => Column(
            children: [
              control(
                selected,
                onChanged: (index) {
                  selections.add(index);
                  setState(() => selected = index);
                },
              ),
            ],
          ),
        ),
      ),
    );
    final thumb = find.byType(AnimatedPositioned);
    final start = tester.getTopLeft(thumb).dx;

    await tester.tap(find.text('On you'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final midway = tester.getTopLeft(thumb).dx;
    await tester.pumpAndSettle();
    final end = tester.getTopLeft(thumb).dx;

    expect(selections, [1]);
    expect(midway, greaterThan(start));
    expect(end, greaterThan(midway));

    await tester.tap(find.text('On you'));
    expect(selections, [1]);
  });

  testWidgets('announced as tabs with their selected state', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(sewlectTestApp(Column(children: [control(1)])));
    expect(
      tester.getSemantics(find.text('On you')),
      matchesSemantics(
        label: 'On you',
        hasSelectedState: true,
        isSelected: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
      ),
    );
    expect(
      tester.getSemantics(find.text('Pieces')),
      matchesSemantics(
        label: 'Pieces',
        hasSelectedState: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
      ),
    );
    semantics.dispose();
  });

  testWidgets('the control keeps a 44 px touch height', (tester) async {
    await tester.pumpWidget(sewlectTestApp(Column(children: [control(0)])));
    expect(
      tester.getSize(find.byType(SewlectSegmentedControl)).height,
      greaterThanOrEqualTo(44),
    );
  });
}
