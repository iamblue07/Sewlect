import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  const stops = 11;
  const width = 320.0;

  String label(int index) => index == stops - 1 ? 'No limit' : '€${index * 10}';

  Widget slider(int index, ValueChanged<int> onChanged) => Center(
    child: SizedBox(
      width: width,
      child: SewlectTapeSlider(
        stops: stops,
        index: index,
        onChanged: onChanged,
        semanticLabel: 'Budget',
        valueLabelOf: label,
        startLabel: '€0',
        endLabel: 'No limit',
      ),
    ),
  );

  Widget stateful(List<int> changes, {int initial = 0}) {
    var index = initial;
    return StatefulBuilder(
      builder: (context, setState) => slider(index, (value) {
        changes.add(value);
        setState(() => index = value);
      }),
    );
  }

  for (final (name, index) in [('first', 0), ('middle', 5), ('last', 10)]) {
    testWidgets('golden at the $name stop', tags: goldenTag, (tester) async {
      await pumpGolden(
        tester,
        slider(index, (_) {}),
        size: const Size(360, 100),
      );
      await expectGolden('tape_slider_$name');
    });
  }

  testWidgets('tapping jumps to the nearest stop with a haptic', (
    tester,
  ) async {
    final haptics = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          haptics.add(call.arguments);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final changes = <int>[];
    await tester.pumpWidget(sewlectTestApp(stateful(changes)));
    final box = tester.getRect(find.byType(SewlectTapeSlider));

    await tester.tapAt(Offset(box.left + box.width * 0.52, box.center.dy));
    await tester.pumpAndSettle();

    expect(changes, [5]);
    expect(haptics, ['HapticFeedbackType.selectionClick']);
  });

  testWidgets('dragging snaps through the stops to the end', (tester) async {
    final changes = <int>[];
    await tester.pumpWidget(sewlectTestApp(stateful(changes)));
    final box = tester.getRect(find.byType(SewlectTapeSlider));

    await tester.dragFrom(
      Offset(box.left + 13, box.center.dy),
      Offset(box.width, 0),
    );
    await tester.pumpAndSettle();

    expect(changes.last, stops - 1);
    expect(changes, orderedEquals(changes.toSet().toList()..sort()));
  });

  testWidgets('is an adjustable control with a value label', (tester) async {
    final semantics = tester.ensureSemantics();
    final changes = <int>[];
    await tester.pumpWidget(sewlectTestApp(stateful(changes, initial: 3)));

    expect(
      tester.getSemantics(find.byType(SewlectTapeSlider)),
      matchesSemantics(
        label: 'Budget',
        value: '€30',
        increasedValue: '€40',
        decreasedValue: '€20',
        isSlider: true,
        hasIncreaseAction: true,
        hasDecreaseAction: true,
        isFocusable: true,
        hasFocusAction: true,
      ),
    );

    tester.semantics.performAction(
      find.semantics.byLabel('Budget'),
      SemanticsAction.increase,
    );
    await tester.pumpAndSettle();

    expect(changes, [4]);
    semantics.dispose();
  });

  testWidgets('keyboard arrows move one stop', (tester) async {
    final changes = <int>[];
    await tester.pumpWidget(sewlectTestApp(stateful(changes, initial: 5)));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();

    expect(changes, [6, 5, 4]);
  });
}
