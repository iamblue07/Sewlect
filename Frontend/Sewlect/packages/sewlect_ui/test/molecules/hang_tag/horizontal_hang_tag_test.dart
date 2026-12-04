import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  Widget tags() => const Padding(
    padding: EdgeInsets.all(12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HorizontalHangTag(price: 187, percent: 88, caption: 'match · 4 pieces'),
        SizedBox(height: 12),
        HorizontalHangTag(price: 1249.5, caption: '5 pieces'),
      ],
    ),
  );

  testWidgets('with and without a match', tags: goldenTag, (tester) async {
    await pumpGolden(
      tester,
      tags(),
      size: const Size(300, 190),
      disableAnimations: true,
    );

    await expectGolden('horizontal_hang_tag');
  });

  testWidgets('the ring is hidden without a match', (tester) async {
    await tester.pumpWidget(
      sewlectTestApp(
        const HorizontalHangTag(price: 99, caption: '3 pieces'),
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
        const HorizontalHangTag(
          price: 187,
          percent: 88,
          caption: 'match · 4 pieces',
        ),
        disableAnimations: true,
      ),
    );

    final label = tester
        .getSemantics(
          find
              .descendant(
                of: find.byType(HorizontalHangTag),
                matching: find.byType(MergeSemantics),
              )
              .first,
        )
        .label;

    expect(label, contains('€187'));
    expect(label, contains('match · 4 pieces'));
    semantics.dispose();
  });

  testWidgets('the outline is notched on the left', (tester) async {
    const outline = HorizontalHangTagOutline();
    const rect = Rect.fromLTWH(0, 0, 200, 60);
    final path = outline.outerPath(rect);

    expect(path.contains(const Offset(1, 1)), isFalse);
    expect(path.contains(const Offset(1, 59)), isFalse);
    expect(path.contains(const Offset(1, 30)), isTrue);
    expect(path.contains(const Offset(199, 30)), isTrue);
    expect(path.contains(const Offset(100, 1)), isTrue);
  });
}
