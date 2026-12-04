import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  Widget composer(
    TextEditingController controller, {
    ValueChanged<String>? onSend,
    bool busy = false,
  }) => Center(
    child: SizedBox(
      width: 340,
      child: SewlectComposer(
        controller: controller,
        hint: 'Message your stylist…',
        fieldLabel: 'Message',
        sendLabel: 'Send message',
        busyLabel: 'Sending',
        busy: busy,
        maxLength: 1000,
        onSend: onSend ?? (_) {},
      ),
    ),
  );

  TextEditingController textController([String text = '']) {
    final controller = TextEditingController(text: text);
    addTearDown(controller.dispose);
    return controller;
  }

  testWidgets('blank text cannot be sent', (tester) async {
    final sent = <String>[];
    await tester.pumpWidget(
      sewlectTestApp(
        composer(textController('   '), onSend: sent.add),
        disableAnimations: true,
      ),
    );

    await tester.tap(find.byType(SewlectOrbButton));

    expect(sent, isEmpty);
  });

  testWidgets('typed text is sent, but not while busy', (tester) async {
    final sent = <String>[];
    final controller = textController('A wedding');
    await tester.pumpWidget(
      sewlectTestApp(
        composer(controller, onSend: sent.add),
        disableAnimations: true,
      ),
    );

    await tester.tap(find.byType(SewlectOrbButton));
    expect(sent, ['A wedding']);

    await tester.pumpWidget(
      sewlectTestApp(
        composer(controller, onSend: sent.add, busy: true),
        disableAnimations: true,
      ),
    );
    await tester.tap(find.byType(SewlectOrbButton));
    expect(sent, ['A wedding']);
  });

  for (final (name, text, busy) in [
    ('empty', '', false),
    (
      'long',
      'My sister graduates in June and the ceremony is outdoors, so I want '
          'something smart that will not be too warm in the afternoon.',
      false,
    ),
    ('busy', '', true),
  ]) {
    testWidgets('golden: composer $name', tags: goldenTag, (tester) async {
      await pumpGolden(
        tester,
        composer(textController(text), busy: busy),
        size: const Size(360, 160),
        disableAnimations: true,
        animating: true,
      );

      await expectGolden('composer_$name');
    });
  }
}
