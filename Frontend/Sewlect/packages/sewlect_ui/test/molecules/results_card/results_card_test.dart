import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';
import 'package:sewlect_ui/testing.dart';

import '../../helpers/golden_harness.dart';

void main() {
  Widget sized(Widget child) =>
      Center(child: SizedBox(width: 320, child: child));

  Widget done({VoidCallback? onAction}) => ResultsCard.done(
    message: 'Your outfits are ready',
    images: const [
      SwatchImage(color: Color(0xFFC9DBFF)),
      SwatchImage(color: Color(0xFF7FA6FF)),
      null,
    ],
    actionLabel: 'View 24 outfits',
    onAction: onAction ?? () {},
  );

  testWidgets('the finished card opens the results', (tester) async {
    var opened = 0;
    await tester.pumpWidget(
      sewlectTestApp(
        sized(done(onAction: () => opened++)),
        disableAnimations: true,
      ),
    );

    await tester.tap(find.text('View 24 outfits'));

    expect(opened, 1);
  });

  testWidgets('the searching card can leave out its orb', (tester) async {
    await tester.pumpWidget(
      sewlectTestApp(
        sized(
          const ResultsCard.searching(
            message: 'Finding outfits',
            showOrb: false,
          ),
        ),
        disableAnimations: true,
      ),
    );

    expect(find.text('Finding outfits'), findsOneWidget);
    expect(find.byType(ShimmeringOrb), findsNothing);
  });

  for (final (name, card) in [
    (
      'searching',
      const ResultsCard.searching(
        message: "Finding outfits… You can leave; they'll be here.",
      ),
    ),
    ('done', done()),
    (
      'failed',
      ResultsCard.message(
        message: "That search didn't work out.",
        actionLabel: 'Start a new chat',
        onAction: () {},
      ),
    ),
  ]) {
    testWidgets('golden: results card $name', tags: goldenTag, (tester) async {
      await pumpGolden(
        tester,
        sized(card),
        size: const Size(340, 240),
        disableAnimations: true,
        animating: true,
      );

      await expectGolden('results_card_$name');
    });
  }
}
