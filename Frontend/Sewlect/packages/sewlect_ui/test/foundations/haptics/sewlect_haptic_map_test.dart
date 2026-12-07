import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

void main() {
  test('the map gives each action its strength', () {
    const expected = {
      SewlectHapticAction.select: SewlectHapticFeedback.selection,
      SewlectHapticAction.press: SewlectHapticFeedback.lightImpact,
      SewlectHapticAction.like: SewlectHapticFeedback.lightImpact,
      SewlectHapticAction.save: SewlectHapticFeedback.lightImpact,
      SewlectHapticAction.toggle: SewlectHapticFeedback.lightImpact,
      SewlectHapticAction.swipeCommit: SewlectHapticFeedback.lightImpact,
      SewlectHapticAction.swap: SewlectHapticFeedback.mediumImpact,
      SewlectHapticAction.add: SewlectHapticFeedback.mediumImpact,
      SewlectHapticAction.remove: SewlectHapticFeedback.mediumImpact,
      SewlectHapticAction.apply: SewlectHapticFeedback.mediumImpact,
      SewlectHapticAction.retire: SewlectHapticFeedback.mediumImpact,
      SewlectHapticAction.error: SewlectHapticFeedback.error,
    };

    expect(expected.keys, SewlectHapticAction.values);
    for (final MapEntry(:key, :value) in expected.entries) {
      expect(key.feedback, value, reason: key.name);
    }
  });

  testWidgets('each strength is its own platform haptic', (tester) async {
    final played = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          played.add(call.arguments);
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

    for (final action in [
      SewlectHapticAction.select,
      SewlectHapticAction.like,
      SewlectHapticAction.swap,
      SewlectHapticAction.error,
    ]) {
      await SewlectHaptics.action(action);
    }
    await SewlectHaptics.play(SewlectHapticFeedback.none);

    expect(played, [
      'HapticFeedbackType.selectionClick',
      'HapticFeedbackType.lightImpact',
      'HapticFeedbackType.mediumImpact',
      'HapticFeedbackType.heavyImpact',
    ]);
  });
}
