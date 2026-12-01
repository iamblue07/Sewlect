import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  void noop() {}

  testWidgets('glass and plain states', tags: goldenTag, (tester) async {
    await pumpGolden(
      tester,
      Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SewlectIconButton.glass(
              icon: SewlectIconName.back,
              semanticLabel: 'Back',
              onPressed: noop,
            ),
            SewlectIconButton.glass(
              icon: SewlectIconName.share,
              semanticLabel: 'Share',
              onPressed: noop,
            ),
            const SewlectIconButton.glass(
              icon: SewlectIconName.more,
              semanticLabel: 'More',
              onPressed: null,
            ),
            SewlectIconButton.plain(
              icon: SewlectIconName.heart,
              selectedIcon: SewlectIconName.heart,
              semanticLabel: 'Like',
              count: 132,
              onPressed: noop,
            ),
            SewlectIconButton.plain(
              icon: SewlectIconName.heart,
              selectedIcon: SewlectIconName.heart,
              selected: true,
              semanticLabel: 'Like',
              count: 133,
              onPressed: noop,
            ),
            SewlectIconButton.plain(
              icon: SewlectIconName.bookmark,
              selectedIcon: SewlectIconName.bookmark,
              selected: true,
              semanticLabel: 'Save',
              onPressed: noop,
            ),
            const SewlectIconButton.plain(
              icon: SewlectIconName.share,
              semanticLabel: 'Share',
              onPressed: null,
            ),
          ],
        ),
      ),
      size: const Size(360, 140),
    );
    await expectGolden('icon_button_states');
  });

  testWidgets('focused glass button', tags: goldenTag, (tester) async {
    await pumpGolden(
      tester,
      Center(
        child: SewlectIconButton.glass(
          icon: SewlectIconName.back,
          semanticLabel: 'Back',
          onPressed: noop,
        ),
      ),
      size: const Size(100, 80),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    await expectGolden('icon_button_focused');
  });

  testWidgets('a toggle is announced with its toggled state', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      sewlectTestApp(
        Center(
          child: SewlectIconButton.plain(
            icon: SewlectIconName.heart,
            selectedIcon: SewlectIconName.heart,
            selected: true,
            semanticLabel: 'Like',
            onPressed: noop,
          ),
        ),
      ),
    );
    expect(
      tester.getSemantics(find.byType(SewlectIconButton)),
      matchesSemantics(
        label: 'Like',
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
    semantics.dispose();
  });

  testWidgets('both styles keep a 44 px touch target', (tester) async {
    await tester.pumpWidget(
      sewlectTestApp(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SewlectIconButton.glass(
              icon: SewlectIconName.back,
              semanticLabel: 'Back',
              onPressed: noop,
            ),
            SewlectIconButton.plain(
              icon: SewlectIconName.share,
              semanticLabel: 'Share',
              onPressed: noop,
            ),
          ],
        ),
      ),
    );
    for (final element in find.byType(SewlectPressable).evaluate()) {
      final size = (element.renderObject! as RenderBox).size;
      expect(size.width, greaterThanOrEqualTo(44));
      expect(size.height, greaterThanOrEqualTo(44));
    }
  });
}
