import 'dart:io';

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
      size: const Size(380, 480),
    );
    await expectGolden('icon_sheet');
  });

  test('every icon has one stroke weight and round corners', () {
    for (final name in SewlectIconName.values) {
      final files = [
        name.fileName,
        if (name.hasFilled) '${name.fileName}_filled',
      ];
      for (final file in files) {
        final svg = File('assets/icons/$file.svg').readAsStringSync();
        expect(svg, contains('stroke-width="1.7"'), reason: file);
        expect(svg, contains('stroke-linecap="round"'), reason: file);
        expect(svg, contains('stroke-linejoin="round"'), reason: file);
      }
    }
  });

  test('the home, saved and profile tabs have filled icons', () {
    expect(SewlectIconName.home.hasFilled, isTrue);
    expect(SewlectIconName.bookmark.hasFilled, isTrue);
    expect(SewlectIconName.user.hasFilled, isTrue);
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
