import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  const outline = RoundedRectOutline(16);
  const box = SizedBox(width: 20, height: 20);

  List<Object?> recordHaptics(WidgetTester tester) {
    final calls = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          calls.add(call.arguments);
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
    return calls;
  }

  Widget pressable({
    VoidCallback? onPressed,
    bool busy = false,
    SewlectHapticFeedback haptic = SewlectHapticFeedback.none,
    FocusNode? focusNode,
  }) => Center(
    child: SewlectPressable(
      onPressed: onPressed,
      outline: outline,
      busy: busy,
      busyLabel: 'Working',
      haptic: haptic,
      focusNode: focusNode,
      label: 'Action',
      child: box,
    ),
  );

  testWidgets('a tap fires the callback', (tester) async {
    var taps = 0;
    await tester.pumpWidget(sewlectTestApp(pressable(onPressed: () => taps++)));
    await tester.tap(find.byType(SewlectPressable));
    expect(taps, 1);
  });

  testWidgets('disabled and busy ignore taps', (tester) async {
    var taps = 0;
    await tester.pumpWidget(sewlectTestApp(pressable()));
    await tester.tap(find.byType(SewlectPressable));
    await tester.pumpWidget(
      sewlectTestApp(pressable(onPressed: () => taps++, busy: true)),
    );
    await tester.tap(find.byType(SewlectPressable));
    expect(taps, 0);
  });

  testWidgets('Enter and Space activate when focused', (tester) async {
    var taps = 0;
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);
    await tester.pumpWidget(
      sewlectTestApp(pressable(onPressed: () => taps++, focusNode: focusNode)),
    );
    focusNode.requestFocus();
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(taps, 2);
  });

  testWidgets('the haptic fires only when the atom opts in', (tester) async {
    final haptics = recordHaptics(tester);
    await tester.pumpWidget(sewlectTestApp(pressable(onPressed: () {})));
    await tester.tap(find.byType(SewlectPressable));
    expect(haptics, isEmpty);

    await tester.pumpWidget(
      sewlectTestApp(
        pressable(onPressed: () {}, haptic: SewlectHapticFeedback.lightImpact),
      ),
    );
    await tester.tap(find.byType(SewlectPressable));
    expect(haptics, ['HapticFeedbackType.lightImpact']);
  });

  testWidgets('a press scales down and dims', (tester) async {
    await tester.pumpWidget(sewlectTestApp(pressable(onPressed: () {})));
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(SewlectPressable)),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale,
      0.97,
    );
    expect(
      tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity,
      0.8,
    );
    await gesture.up();
  });

  testWidgets('reduced motion only dims', (tester) async {
    await tester.pumpWidget(
      sewlectTestApp(pressable(onPressed: () {}), disableAnimations: true),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(SewlectPressable)),
    );
    await tester.pumpAndSettle();

    expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, 1);
    expect(
      tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity,
      0.8,
    );
    await gesture.up();
  });

  testWidgets('a small atom still gets a 44 by 44 touch target', (
    tester,
  ) async {
    await tester.pumpWidget(sewlectTestApp(pressable(onPressed: () {})));
    final size = tester.getSize(find.byType(SewlectPressable));
    expect(size.width, greaterThanOrEqualTo(44));
    expect(size.height, greaterThanOrEqualTo(44));
  });

  testWidgets('disabled is announced and not focusable', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(sewlectTestApp(pressable()));
    expect(
      tester.getSemantics(find.byType(SewlectPressable)),
      matchesSemantics(label: 'Action', isButton: true, hasEnabledState: true),
    );
    semantics.dispose();
  });

  testWidgets('busy announces the busy label and drops the tap action', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      sewlectTestApp(pressable(onPressed: () {}, busy: true)),
    );
    expect(
      tester.getSemantics(find.byType(SewlectPressable)),
      matchesSemantics(
        label: 'Action',
        value: 'Working',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        isLiveRegion: true,
        isFocusable: true,
        hasFocusAction: true,
      ),
    );
    semantics.dispose();
  });
}
