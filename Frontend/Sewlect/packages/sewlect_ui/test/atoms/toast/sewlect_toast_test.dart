import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';
import 'package:sewlect_ui/src/materials/surface/outline_surface_painter.dart';

import '../../helpers/golden_harness.dart';

void main() {
  void noop() {}

  Widget column(List<Widget> children) => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final child in children) ...[child, const SizedBox(height: 12)],
      ],
    ),
  );

  testWidgets('info, error and expanded error', tags: goldenTag, (
    tester,
  ) async {
    await pumpGolden(
      tester,
      column([
        const SewlectToast(message: 'Saved to your looks.'),
        SewlectToast(
          message: "We couldn't reach Sewlect. Check your connection.",
          tone: SewlectToastTone.error,
          action: SewlectToastAction(label: 'Details', onPressed: noop),
        ),
        SewlectToast(
          message: 'Something went wrong on our side. Try again.',
          tone: SewlectToastTone.error,
          action: SewlectToastAction(label: 'Hide', onPressed: noop),
          detail: 'Reference 3a445b1f-2e53-4d56-9a4c-19613a7bfbc5',
          detailAction: SewlectToastAction(label: 'Copy', onPressed: noop),
        ),
      ]),
      size: const Size(360, 340),
    );
    await expectGolden('toast');
  });

  testWidgets('shows the detail only when given', (tester) async {
    await tester.pumpWidget(
      sewlectTestApp(
        SewlectToast(
          message: 'Message',
          tone: SewlectToastTone.error,
          detailAction: SewlectToastAction(label: 'Copy', onPressed: noop),
        ),
      ),
    );

    expect(find.text('Copy'), findsNothing);

    await tester.pumpWidget(
      sewlectTestApp(
        SewlectToast(
          message: 'Message',
          tone: SewlectToastTone.error,
          detail: 'Reference abc',
          detailAction: SewlectToastAction(label: 'Copy', onPressed: noop),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Reference abc'), findsOneWidget);
    expect(find.text('Copy'), findsOneWidget);
  });

  testWidgets('the actions call back', (tester) async {
    final pressed = <String>[];
    await tester.pumpWidget(
      sewlectTestApp(
        SewlectToast(
          message: 'Message',
          action: SewlectToastAction(
            label: 'Details',
            onPressed: () => pressed.add('details'),
          ),
          detail: 'Reference abc',
          detailAction: SewlectToastAction(
            label: 'Copy',
            onPressed: () => pressed.add('copy'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Details'));
    await tester.tap(find.text('Copy'));

    expect(pressed, ['details', 'copy']);
  });

  testWidgets('the error tone draws an azure outline, no other colour', (
    tester,
  ) async {
    await tester.pumpWidget(
      sewlectTestApp(
        const SewlectToast(message: 'Message', tone: SewlectToastTone.error),
      ),
    );

    final outline = tester
        .widgetList<CustomPaint>(
          find.descendant(
            of: find.byType(SewlectToast),
            matching: find.byType(CustomPaint),
          ),
        )
        .map((paint) => paint.foregroundPainter)
        .whereType<OutlineSurfacePainter>()
        .single;
    expect(outline.borderColor, const SewlectColors().azure);
    expect(outline.color, const SewlectColors().transparent);
  });
}
