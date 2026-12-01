import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  void noop() {}

  Widget column(List<Widget> children) => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final child in children) ...[child, const SizedBox(height: 10)],
      ],
    ),
  );

  testWidgets('enabled, disabled and compact states', tags: goldenTag, (
    tester,
  ) async {
    await pumpGolden(
      tester,
      column([
        SewlectButton.primary(label: 'Sign in', onPressed: noop, expand: true),
        const SewlectButton.primary(label: 'Sign in', onPressed: null),
        SewlectButton.primary(
          label: 'Try it on',
          icon: SewlectIconName.hanger,
          onPressed: noop,
        ),
        SewlectButton.secondary(
          label: 'Keep talking',
          icon: SewlectIconName.bookmark,
          onPressed: noop,
        ),
        const SewlectButton.secondary(label: 'Save', onPressed: null),
        SewlectButton.text(label: 'Create an account', onPressed: noop),
        Row(
          children: [
            SewlectButton.primary(
              label: 'Try on',
              icon: SewlectIconName.hanger,
              size: SewlectButtonSize.compact,
              onPressed: noop,
            ),
            const SizedBox(width: 10),
            SewlectButton.secondary(
              label: 'Later',
              size: SewlectButtonSize.compact,
              onPressed: noop,
            ),
            SewlectButton.text(
              label: 'Skip',
              size: SewlectButtonSize.compact,
              onPressed: noop,
            ),
          ],
        ),
      ]),
      size: const Size(360, 560),
    );
    await expectGolden('button_states');
  });

  testWidgets('busy at a fixed point of the running stitch', tags: goldenTag, (
    tester,
  ) async {
    await pumpGolden(
      tester,
      column([
        SewlectButton.primary(
          label: 'Sign in',
          onPressed: noop,
          busy: true,
          busyLabel: 'Signing in',
          expand: true,
        ),
        SewlectButton.secondary(
          label: 'Keep talking',
          onPressed: noop,
          busy: true,
          busyLabel: 'Sending',
          expand: true,
        ),
      ]),
      size: const Size(360, 160),
      animating: true,
    );
    await tester.pump(const Duration(milliseconds: 350));
    await expectGolden('button_busy');
  });

  testWidgets('busy under reduced motion', tags: goldenTag, (tester) async {
    await pumpGolden(
      tester,
      column([
        SewlectButton.primary(
          label: 'Sign in',
          onPressed: noop,
          busy: true,
          busyLabel: 'Signing in',
          expand: true,
        ),
      ]),
      size: const Size(360, 100),
      disableAnimations: true,
    );
    await expectGolden('button_busy_reduced_motion');
  });

  testWidgets('pressed, captured mid-gesture', tags: goldenTag, (tester) async {
    await pumpGolden(
      tester,
      column([
        SewlectButton.primary(label: 'Sign in', onPressed: noop, expand: true),
      ]),
      size: const Size(360, 100),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(SewlectButton)),
    );
    await tester.pumpAndSettle();
    await expectGolden('button_pressed');
    await gesture.up();
  });

  testWidgets('focused shows the azure outline', tags: goldenTag, (
    tester,
  ) async {
    await pumpGolden(
      tester,
      column([
        SewlectButton.primary(label: 'Sign in', onPressed: noop, expand: true),
      ]),
      size: const Size(360, 100),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    await expectGolden('button_focused');
  });

  testWidgets('busy keeps the size and ignores taps', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      sewlectTestApp(
        Center(
          child: SewlectButton.primary(
            label: 'Sign in',
            onPressed: () => taps++,
          ),
        ),
      ),
    );
    final idle = tester.getSize(find.byType(SewlectButton));
    await tester.pumpWidget(
      sewlectTestApp(
        Center(
          child: SewlectButton.primary(
            label: 'Sign in',
            onPressed: () => taps++,
            busy: true,
            busyLabel: 'Signing in',
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byType(SewlectButton));
    expect(tester.getSize(find.byType(SewlectButton)), idle);
    expect(taps, 0);
  });

  testWidgets('primary clicks a light impact; others stay silent', (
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
    await tester.pumpWidget(
      sewlectTestApp(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SewlectButton.primary(label: 'Primary', onPressed: noop),
            SewlectButton.secondary(label: 'Secondary', onPressed: noop),
            SewlectButton.text(label: 'Text', onPressed: noop),
          ],
        ),
      ),
    );
    for (final label in ['Primary', 'Secondary', 'Text']) {
      await tester.tap(find.text(label));
    }
    expect(haptics, ['HapticFeedbackType.lightImpact']);
  });

  testWidgets('announced as a button with its label and state', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      sewlectTestApp(
        const Center(
          child: SewlectButton.secondary(label: 'Save', onPressed: null),
        ),
      ),
    );
    expect(
      tester.getSemantics(find.byType(SewlectButton)),
      matchesSemantics(label: 'Save', isButton: true, hasEnabledState: true),
    );
    semantics.dispose();
  });

  testWidgets('compact text buttons keep a 44 px touch target', (tester) async {
    await tester.pumpWidget(
      sewlectTestApp(
        Center(
          child: SewlectButton.text(
            label: 'Skip',
            size: SewlectButtonSize.compact,
            onPressed: noop,
          ),
        ),
      ),
    );
    final size = tester.getSize(find.byType(SewlectPressable));
    expect(size.height, greaterThanOrEqualTo(44));
    expect(size.width, greaterThanOrEqualTo(44));
  });
}
