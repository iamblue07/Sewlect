import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  testWidgets('icon sheet', tags: goldenTag, (tester) async {
    const colors = SewlectColors();
    const text = SewlectTextStyles();
    Widget cell(SewlectIconName name, {bool filled = false}) => SizedBox(
      width: 64,
      child: Column(
        children: [
          SewlectIcon(name, filled: filled, color: colors.ink),
          const SizedBox(height: 4),
          Text(
            filled ? '${name.name}·filled' : name.name,
            style: text.caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
    await pumpGolden(
      tester,
      Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          spacing: 8,
          runSpacing: 14,
          children: [
            for (final name in SewlectIconName.values) ...[
              cell(name),
              if (name.hasFilled) cell(name, filled: true),
            ],
          ],
        ),
      ),
      size: const Size(380, 420),
    );
    await expectGolden('icon_sheet');
  });

  testWidgets('falls back to the ambient icon theme', (tester) async {
    await tester.pumpWidget(
      sewlectTestApp(
        const IconTheme(
          data: IconThemeData(size: 18, color: Color(0xFF2F6BFF)),
          child: Center(child: SewlectIcon(SewlectIconName.heart)),
        ),
      ),
    );
    expect(tester.getSize(find.byType(SewlectIcon)), const Size(18, 18));
  });
}
