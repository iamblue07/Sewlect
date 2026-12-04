import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  const spec = StylistSpec();

  Widget button({VoidCallback? onPressed, bool busy = false}) =>
      SewlectOrbButton(
        icon: SewlectIconName.send,
        semanticLabel: 'Send',
        onPressed: onPressed,
        size: spec.composerOrbSize,
        iconSize: spec.composerSendIconSize,
        busy: busy,
        busyLabel: 'Sending',
      );

  testWidgets('a tap calls back', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      sewlectTestApp(
        Center(child: button(onPressed: () => taps++)),
        disableAnimations: true,
      ),
    );

    await tester.tap(find.byType(SewlectOrbButton));

    expect(taps, 1);
  });

  testWidgets('golden: orb button states', tags: goldenTag, (tester) async {
    await pumpGolden(
      tester,
      Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            button(onPressed: () {}),
            button(),
            button(onPressed: () {}, busy: true),
            ShimmeringOrb(size: spec.composerOrbSize, shimmering: true),
          ],
        ),
      ),
      size: const Size(280, 90),
      disableAnimations: true,
      animating: true,
    );

    await expectGolden('orb_button_states');
  });
}
