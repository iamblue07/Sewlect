import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  const title = 'Garden wedding in June';
  const body =
      'A light, relaxed look for an outdoor wedding, around €200, in soft '
      'blues and neutrals.';

  Widget sized(Widget child) =>
      Center(child: SizedBox(width: 320, child: child));

  Widget current({VoidCallback? onPrimary, VoidCallback? onSecondary}) =>
      PlanCard(
        overline: 'Search plan',
        title: title,
        body: body,
        primaryLabel: 'Find outfits',
        onPrimary: onPrimary,
        secondaryLabel: 'Keep talking',
        onSecondary: onSecondary,
      );

  testWidgets('both choices call back', (tester) async {
    var found = 0;
    var talked = 0;
    await tester.pumpWidget(
      sewlectTestApp(
        sized(current(onPrimary: () => found++, onSecondary: () => talked++)),
        disableAnimations: true,
      ),
    );

    await tester.tap(find.text('Find outfits'));
    await tester.tap(find.text('Keep talking'));

    expect((found, talked), (1, 1));
  });

  for (final (name, card) in [
    ('current', current(onPrimary: () {}, onSecondary: () {})),
    (
      'confirmed',
      const PlanCard.confirmed(
        overline: 'Search plan',
        title: title,
        body: body,
        markLabel: 'Confirmed',
      ),
    ),
    (
      'superseded',
      const PlanCard.superseded(
        overline: 'Search plan',
        title: title,
        body: body,
        note: 'Replaced by a newer plan',
      ),
    ),
  ]) {
    testWidgets('golden: plan card $name', tags: goldenTag, (tester) async {
      await pumpGolden(
        tester,
        sized(card),
        size: const Size(340, 260),
        disableAnimations: true,
      );

      await expectGolden('plan_card_$name');
    });
  }
}
