import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  Widget row({
    String title = 'Garden wedding in June',
    String status = 'Searching',
    bool active = true,
    VoidCallback? onPressed,
    VoidCallback? onDelete,
  }) => HistoryRow(
    title: title,
    statusLabel: status,
    date: 'Today',
    active: active,
    onPressed: onPressed ?? () {},
    deleteLabel: 'Delete chat',
    onDelete: onDelete ?? () {},
  );

  Widget sized(Widget child) =>
      Center(child: SizedBox(width: 340, child: child));

  testWidgets('opening and deleting are separate', (tester) async {
    final semantics = tester.ensureSemantics();
    var opened = 0;
    var deleted = 0;
    await tester.pumpWidget(
      sewlectTestApp(
        sized(row(onPressed: () => opened++, onDelete: () => deleted++)),
        disableAnimations: true,
      ),
    );

    await tester.tap(find.text('Garden wedding in June'));
    await tester.tap(find.bySemanticsLabel('Delete chat'));

    expect((opened, deleted), (1, 1));
    semantics.dispose();
  });

  testWidgets('golden: history rows', tags: goldenTag, (tester) async {
    await pumpGolden(
      tester,
      sized(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            row(),
            const SizedBox(height: 12),
            row(
              title:
                  'Smart casual for the office, with something warmer for '
                  'the walk home in November',
              status: 'Done',
              active: false,
            ),
          ],
        ),
      ),
      size: const Size(360, 240),
      disableAnimations: true,
    );

    await expectGolden('history_row_states');
  });
}
