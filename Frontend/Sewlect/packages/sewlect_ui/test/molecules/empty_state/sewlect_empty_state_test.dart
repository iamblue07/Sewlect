import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  Widget state({VoidCallback? onAction, String? actionLabel}) => Center(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: SewlectEmptyState(
        icon: SewlectIconName.bookmark,
        title: 'Nothing saved yet',
        message: 'Save an outfit and it will wait for you here.',
        actionLabel: actionLabel,
        onAction: onAction,
      ),
    ),
  );

  testWidgets('the action calls back', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      sewlectTestApp(
        state(actionLabel: 'Browse the feed', onAction: () => taps++),
        disableAnimations: true,
      ),
    );

    await tester.tap(find.text('Browse the feed'));

    expect(taps, 1);
  });

  testWidgets('without an action there is no button', (tester) async {
    await tester.pumpWidget(sewlectTestApp(state(), disableAnimations: true));

    expect(find.byType(SewlectButton), findsNothing);
  });

  testWidgets('golden: empty state', tags: goldenTag, (tester) async {
    await pumpGolden(
      tester,
      state(actionLabel: 'Browse the feed', onAction: () {}),
      size: const Size(320, 280),
      disableAnimations: true,
    );

    await expectGolden('sewlect_empty_state');
  });
}
