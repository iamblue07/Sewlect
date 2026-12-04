import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  Widget rail() => const Center(
    child: SizedBox(
      width: 340,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ThreadRail(
            anchor: ThreadAnchor.orb,
            connectAbove: false,
            child: ChatBubble.assistant(text: 'What is the occasion?'),
          ),
          ThreadRail(child: ChatBubble.user(text: 'A summer wedding.')),
          ThreadRail(
            anchor: ThreadAnchor.thinking,
            connectBelow: false,
            semanticLabel: 'Stylist is typing',
            child: SizedBox.shrink(),
          ),
        ],
      ),
    ),
  );

  testWidgets('the thinking turn announces itself', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(sewlectTestApp(rail(), disableAnimations: true));

    expect(find.bySemanticsLabel('Stylist is typing'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('the thinking orb shimmers unless motion is reduced', (
    tester,
  ) async {
    await tester.pumpWidget(sewlectTestApp(rail(), disableAnimations: true));
    await tester.pumpAndSettle();

    expect(tester.hasRunningAnimations, isFalse);

    await tester.pumpWidget(sewlectTestApp(rail()));
    await tester.pump();

    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('golden: thread rail', tags: goldenTag, (tester) async {
    await pumpGolden(
      tester,
      rail(),
      size: const Size(360, 220),
      disableAnimations: true,
    );

    await expectGolden('thread_rail');
  });
}
