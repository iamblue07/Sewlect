import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  testWidgets('selectable, selected, action and disabled', tags: goldenTag, (
    tester,
  ) async {
    await pumpGolden(
      tester,
      Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          spacing: 6,
          children: [
            SewlectChip.selectable(
              label: 'Minimalist',
              selected: true,
              onChanged: (_) {},
            ),
            SewlectChip.selectable(
              label: 'Streetwear',
              selected: false,
              onChanged: (_) {},
            ),
            SewlectChip.action(label: 'More formal', onPressed: () {}),
            const SewlectChip.selectable(
              label: 'Sporty',
              selected: false,
              onChanged: null,
            ),
            const SewlectChip.selectable(
              label: 'Classic',
              selected: true,
              onChanged: null,
            ),
          ],
        ),
      ),
      size: const Size(360, 130),
    );
    await expectGolden('chip_states');
  });

  testWidgets('display chips, plain and selected', tags: goldenTag, (
    tester,
  ) async {
    await pumpGolden(
      tester,
      const Padding(
        padding: EdgeInsets.all(16),
        child: Wrap(
          spacing: 6,
          children: [
            SewlectChip.display(label: 'classic'),
            SewlectChip.display(label: 'minimalist', selected: true),
          ],
        ),
      ),
      size: const Size(260, 70),
      disableAnimations: true,
    );
    await expectGolden('chip_display');
  });

  testWidgets('a display chip is not interactive', (tester) async {
    await tester.pumpWidget(
      sewlectTestApp(
        const SewlectChip.display(label: 'classic'),
        disableAnimations: true,
      ),
    );

    expect(find.text('classic'), findsOneWidget);
    expect(find.byType(SewlectPressable), findsNothing);
  });

  testWidgets('a toggle chip shows a check and is announced as a switch', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var on = true;
    await tester.pumpWidget(
      sewlectTestApp(
        StatefulBuilder(
          builder: (context, setState) => Center(
            child: SewlectChip.toggle(
              label: on ? 'Using it' : 'Use it',
              selected: on,
              onChanged: (value) => setState(() => on = value),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SewlectIcon), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(SewlectChip)),
      matchesSemantics(
        label: 'Using it',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        hasToggledState: true,
        isToggled: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
      ),
    );

    await tester.tap(find.byType(SewlectChip));
    await tester.pumpAndSettle();

    expect(on, isFalse);
    expect(find.byType(SewlectIcon), findsNothing);
    expect(find.text('Use it'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('selection toggles, clicks and is announced', (tester) async {
    final semantics = tester.ensureSemantics();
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
    var selected = false;
    await tester.pumpWidget(
      sewlectTestApp(
        StatefulBuilder(
          builder: (context, setState) => Center(
            child: SewlectChip.selectable(
              label: 'Casual',
              selected: selected,
              onChanged: (value) => setState(() => selected = value),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Casual'));
    await tester.pumpAndSettle();

    expect(selected, isTrue);
    expect(haptics, ['HapticFeedbackType.selectionClick']);
    expect(
      tester.getSemantics(find.byType(SewlectChip)),
      matchesSemantics(
        label: 'Casual',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        hasSelectedState: true,
        isSelected: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
      ),
    );
    semantics.dispose();
  });
}
