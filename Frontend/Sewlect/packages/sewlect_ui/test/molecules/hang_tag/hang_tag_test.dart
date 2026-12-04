import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  const swing = HangTagSpec();

  Widget tags() => const Padding(
    padding: EdgeInsets.all(24),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HangTag(price: 187, percent: 88, caption: 'match · 4 pieces'),
        HangTag(price: 1249.5, caption: '5 pieces', rotation: -2),
      ],
    ),
  );

  double angleOf(WidgetTester tester, Finder tag) {
    final transform = tester.widget<Transform>(
      find.descendant(of: tag, matching: find.byType(Transform)).first,
    );
    return math.asin(transform.transform.storage[1]) * 180 / math.pi;
  }

  testWidgets('with and without a match', tags: goldenTag, (tester) async {
    await pumpGolden(
      tester,
      tags(),
      size: const Size(340, 190),
      disableAnimations: true,
    );

    await expectGolden('hang_tag');
  });

  testWidgets('the ring is hidden without a match', (tester) async {
    await tester.pumpWidget(
      sewlectTestApp(
        const HangTag(price: 99, caption: '3 pieces'),
        disableAnimations: true,
      ),
    );

    expect(find.byType(MatchRing), findsNothing);
    expect(find.text('3 pieces'), findsOneWidget);
  });

  testWidgets('it announces the price, the match and the caption', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      sewlectTestApp(
        const HangTag(price: 187, percent: 88, caption: 'match · 4 pieces'),
        disableAnimations: true,
      ),
    );

    final label = tester
        .getSemantics(
          find
              .descendant(
                of: find.byType(HangTag),
                matching: find.byType(MergeSemantics),
              )
              .first,
        )
        .label;

    expect(label, contains('€187'));
    expect(find.bySemanticsLabel('88%'), findsOneWidget);
    expect(label, contains('match · 4 pieces'));
    semantics.dispose();
  });

  testWidgets('it swings in once and settles on its rotation', (tester) async {
    await tester.pumpWidget(
      sewlectTestApp(
        const HangTag(price: 99, caption: '3 pieces', rotation: 1),
      ),
    );

    expect(
      angleOf(tester, find.byType(HangTag)),
      closeTo(1 + swing.swingDegrees, 0.5),
    );

    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 50));
    expect(angleOf(tester, find.byType(HangTag)), isNot(closeTo(1, 0.01)));

    await tester.pumpAndSettle();
    expect(angleOf(tester, find.byType(HangTag)), closeTo(1, 0.01));
  });

  testWidgets('it does not swing under reduced motion', (tester) async {
    await tester.pumpWidget(
      sewlectTestApp(
        const HangTag(price: 99, caption: '3 pieces', rotation: 1),
        disableAnimations: true,
      ),
    );

    await tester.pumpAndSettle();

    expect(angleOf(tester, find.byType(HangTag)), closeTo(1, 0.001));
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('swing: false keeps the tag still', (tester) async {
    await tester.pumpWidget(
      sewlectTestApp(
        const HangTag(price: 99, caption: '3 pieces', swing: false),
      ),
    );

    await tester.pumpAndSettle();

    expect(angleOf(tester, find.byType(HangTag)), closeTo(0, 0.001));
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('it swings when asked later, and only once', (tester) async {
    Widget tag({required bool swing}) =>
        sewlectTestApp(HangTag(price: 99, caption: '3 pieces', swing: swing));

    await tester.pumpWidget(tag(swing: false));
    await tester.pumpAndSettle();
    expect(angleOf(tester, find.byType(HangTag)), closeTo(0, 0.001));

    await tester.pumpWidget(tag(swing: true));
    expect(
      angleOf(tester, find.byType(HangTag)),
      closeTo(swing.swingDegrees, 0.5),
    );
    await tester.pumpAndSettle();
    expect(angleOf(tester, find.byType(HangTag)), closeTo(0, 0.01));

    await tester.pumpWidget(tag(swing: false));
    await tester.pumpWidget(tag(swing: true));
    await tester.pump(const Duration(milliseconds: 50));
    expect(angleOf(tester, find.byType(HangTag)), closeTo(0, 0.001));
  });

  testWidgets('the outline notches the top corners', (tester) async {
    const outline = HangTagOutline();
    const rect = Rect.fromLTWH(0, 0, 100, 100);
    final path = outline.outerPath(rect);

    expect(path.contains(const Offset(1, 1)), isFalse);
    expect(path.contains(const Offset(99, 1)), isFalse);
    expect(path.contains(const Offset(50, 1)), isTrue);
    expect(path.contains(const Offset(1, 50)), isTrue);
  });
}
