import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  Widget sheet({
    SewlectSheetAction? primary,
    SewlectSheetAction? secondary,
    double contentHeight = 120,
  }) => Align(
    alignment: Alignment.bottomCenter,
    child: SewlectSheet(
      primary: primary,
      secondary: secondary,
      child: SizedBox(
        height: contentHeight,
        child: const Center(child: Text('Linen shirt')),
      ),
    ),
  );

  testWidgets('with a primary and a secondary action', tags: goldenTag, (
    tester,
  ) async {
    await pumpGolden(
      tester,
      sheet(
        primary: SewlectSheetAction(label: 'Swap in', onPressed: () {}),
        secondary: SewlectSheetAction(label: 'Close', onPressed: () {}),
      ),
      size: const Size(360, 420),
      disableAnimations: true,
    );

    await expectGolden('sewlect_sheet');
  });

  testWidgets('a busy primary action', tags: goldenTag, (tester) async {
    await pumpGolden(
      tester,
      sheet(
        primary: SewlectSheetAction(
          label: 'Swap in',
          busyLabel: 'Swapping in',
          busy: true,
          onPressed: () {},
        ),
      ),
      size: const Size(360, 360),
      disableAnimations: true,
    );

    await expectGolden('sewlect_sheet_busy');
  });

  testWidgets('shows the content and runs the actions', (tester) async {
    var swaps = 0;
    var closes = 0;
    await tester.pumpWidget(
      sewlectTestApp(
        sheet(
          primary: SewlectSheetAction(
            label: 'Swap in',
            onPressed: () => swaps++,
          ),
          secondary: SewlectSheetAction(
            label: 'Close',
            onPressed: () => closes++,
          ),
        ),
        disableAnimations: true,
      ),
    );

    expect(find.text('Linen shirt'), findsOneWidget);

    await tester.tap(find.text('Swap in'));
    await tester.tap(find.text('Close'));

    expect((swaps, closes), (1, 1));
  });

  testWidgets('without actions there is no button', (tester) async {
    await tester.pumpWidget(sewlectTestApp(sheet(), disableAnimations: true));

    expect(find.byType(SewlectButton), findsNothing);
  });

  testWidgets('long content scrolls inside the sheet', (tester) async {
    tester.view
      ..physicalSize = const Size(360, 500) * goldenPixelRatio
      ..devicePixelRatio = goldenPixelRatio;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      sewlectTestApp(
        sheet(
          primary: SewlectSheetAction(label: 'Swap in', onPressed: () {}),
          contentHeight: 2000,
        ),
        disableAnimations: true,
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Swap in'), findsOneWidget);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });

  testWidgets('showSewlectSheet opens it above the page', (tester) async {
    await tester.pumpWidget(
      sewlectTestApp(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showSewlectSheet<void>(
              context: context,
              builder: (_) => const SewlectSheet(child: Text('Piece')),
            ),
            child: const Text('Open'),
          ),
        ),
        disableAnimations: true,
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Piece'), findsOneWidget);
  });
}
