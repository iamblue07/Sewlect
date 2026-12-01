import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  const text = SewlectTextStyles();

  testWidgets('type scale specimen', tags: goldenTag, (tester) async {
    final specimens = [
      ('Display 31', text.display, 'Outfit no. 0427'),
      ('Headline 24', text.headline, '€119'),
      ('Title 20', text.title, 'Smart-casual graduation guest'),
      ('Title small 17', text.titleSmall, 'Stylist'),
      ('Body large 15', text.bodyLarge, 'daniel@sewlect.app'),
      ('Body 13.5', text.body, 'Real pieces, cut and matched to you.'),
      ('Body muted 13.5', text.bodyMuted, 'Your feed uses both.'),
      ('Label 12', text.label, 'Pieces up to €165 each'),
      ('Label strong 12', text.labelStrong, 'Search plan'),
      ('Label muted 12', text.labelMuted, '12 messages left in this chat'),
      ('Caption 10.5', text.caption, 'Feed · Stylist · Saved · Profile'),
      ('Tape numerals 10.5', text.tapeNumerals, 'LOOK 0427 · 150 CM'),
    ];
    await pumpGolden(
      tester,
      Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (role, style, sample) in specimens) ...[
              Text(role, style: text.caption),
              Text(sample, style: style),
              const SizedBox(height: 6),
            ],
            const SizedBox(height: 6),
            Text('SEWLECT', style: text.wordmark(23)),
          ],
        ),
      ),
      size: const Size(380, 640),
    );
    await expectGolden('type_scale');
  });

  test('scale holds only the eight sizes of the design', () {
    final sizes = {
      text.display.fontSize,
      text.headline.fontSize,
      text.title.fontSize,
      text.titleSmall.fontSize,
      text.bodyLarge.fontSize,
      text.body.fontSize,
      text.label.fontSize,
      text.caption.fontSize,
      text.tapeNumerals.fontSize,
    };
    expect(sizes, everyElement(isIn(text.scale)));
  });

  test('muted variants exist only at 12 px and above', () {
    for (final style in [
      text.bodyLargeMuted,
      text.bodyMuted,
      text.labelMuted,
      text.labelStrongMuted,
    ]) {
      expect(style.fontSize, greaterThanOrEqualTo(12));
      expect(style.color, const SewlectColors().muted);
    }
  });
}
