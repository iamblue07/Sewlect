import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  final items = [
    GlassNavItem(
      label: 'Feed',
      icon: (_) => const SewlectIcon(SewlectIconName.home),
      selectedIcon: (_) =>
          const SewlectIcon(SewlectIconName.home, filled: true),
    ),
    GlassNavItem(
      label: 'Stylist',
      icon: (_) => const GlassNavOrbIcon(),
      selectedIcon: (_) => const GlassNavOrbIcon(),
    ),
    GlassNavItem(
      label: 'Saved',
      icon: (_) => const SewlectIcon(SewlectIconName.bookmark),
      selectedIcon: (_) =>
          const SewlectIcon(SewlectIconName.bookmark, filled: true),
    ),
    GlassNavItem(
      label: 'Profile',
      icon: (_) => const SewlectIcon(SewlectIconName.user),
      selectedIcon: (_) =>
          const SewlectIcon(SewlectIconName.user, filled: true),
    ),
  ];

  Widget bar(int selected, {ValueChanged<int>? onSelected}) => Stack(
    children: [
      Positioned.fill(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Content passes under the floating nav and stays readable.',
            style: const SewlectTextStyles().title,
          ),
        ),
      ),
      Align(
        alignment: Alignment.bottomCenter,
        child: GlassNavBar(
          items: items,
          selectedIndex: selected,
          onSelected: onSelected ?? (_) {},
        ),
      ),
    ],
  );

  for (final (index, item) in items.indexed) {
    testWidgets('${item.label} selected', tags: goldenTag, (tester) async {
      await pumpGolden(tester, bar(index), size: const Size(390, 140));
      await expectGolden('glass_nav_bar_${item.label.toLowerCase()}');
    });
  }

  testWidgets(
    'the stitch is half sewn mid-way to the new tab',
    tags: goldenTag,
    (tester) async {
      await pumpGolden(tester, bar(0), size: const Size(390, 140));
      await tester.pumpWidget(sewlectTestApp(bar(1)));
      await tester.pump(const Duration(milliseconds: 125));
      await expectGolden('glass_nav_bar_mid_sew');
      await tester.pumpAndSettle();
    },
  );

  testWidgets('under reduced motion the stitch is sewn at once', (
    tester,
  ) async {
    await tester.pumpWidget(sewlectTestApp(bar(0), disableAnimations: true));
    await tester.pumpWidget(sewlectTestApp(bar(1), disableAnimations: true));
    await tester.pump();

    final sewn = [
      for (final paint in tester.widgetList<CustomPaint>(
        find.descendant(
          of: find.byType(GestureDetector),
          matching: find.byType(CustomPaint),
        ),
      ))
        if (paint.foregroundPainter case final DashedPathPainter stitch)
          stitch.progress,
    ];
    expect(sewn, [0, 1, 0, 0]);
  });

  testWidgets('selecting another tab reports it and clicks', (tester) async {
    final clicks = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          clicks.add(call.arguments);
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
    final selections = <int>[];
    await tester.pumpWidget(sewlectTestApp(bar(0, onSelected: selections.add)));

    await tester.tap(find.text('Saved'));
    await tester.tap(find.text('Feed'));

    expect(selections, [2, 0]);
    expect(clicks, ['HapticFeedbackType.selectionClick']);
  });

  testWidgets('tabs are announced with their selected state', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(sewlectTestApp(bar(1)));

    expect(
      tester.getSemantics(find.bySemanticsLabel('Stylist')),
      matchesSemantics(
        label: 'Stylist',
        isSelected: true,
        hasSelectedState: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Feed')),
      matchesSemantics(
        label: 'Feed',
        hasSelectedState: true,
        hasTapAction: true,
      ),
    );
    semantics.dispose();
  });

  Future<double> bottomWith(
    WidgetTester tester, {
    double padding = 0,
    double keyboard = 0,
  }) async {
    await tester.pumpWidget(
      sewlectTestApp(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: EdgeInsets.only(bottom: padding),
              viewPadding: EdgeInsets.only(bottom: padding),
              viewInsets: EdgeInsets.only(bottom: keyboard),
            ),
            child: bar(0),
          ),
        ),
      ),
    );
    // The bar grows to include the inset, so its tabs are what move.
    return tester.getRect(find.text('Feed')).bottom;
  }

  testWidgets('the bar rises above the system navigation bar', (tester) async {
    final flush = await bottomWith(tester);
    final raised = await bottomWith(tester, padding: 34);

    expect(raised, closeTo(flush - 34, 0.01));
  });

  testWidgets('the keyboard does not lift the bar a second time', (
    tester,
  ) async {
    // With the keyboard up the framework reports no bottom padding, because
    // the keyboard already covers the system bar.
    final flush = await bottomWith(tester);
    final withKeyboard = await bottomWith(tester, keyboard: 300);

    expect(withKeyboard, closeTo(flush, 0.01));
  });

  testWidgets('every tab is at least 44 by 44', (tester) async {
    await tester.pumpWidget(sewlectTestApp(bar(0)));
    for (final item in items) {
      final size = tester.getSize(
        find.ancestor(
          of: find.text(item.label),
          matching: find.byType(GestureDetector),
        ),
      );
      expect(size.width, greaterThanOrEqualTo(44));
      expect(size.height, greaterThanOrEqualTo(44));
    }
  });
}
