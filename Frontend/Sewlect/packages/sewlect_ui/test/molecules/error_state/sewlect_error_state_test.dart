import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  Widget state({
    bool retrying = false,
    bool withDetails = true,
    VoidCallback? onRetry,
  }) => Padding(
    padding: const EdgeInsets.all(16),
    child: SewlectErrorState(
      message: 'We couldn’t reach Sewlect. Check your connection.',
      retryLabel: 'Try again',
      busyLabel: 'Loading',
      retrying: retrying,
      onRetry: onRetry ?? () {},
      detailsLabel: withDetails ? 'Details' : null,
      hideDetailsLabel: withDetails ? 'Hide' : null,
      detail: withDetails ? 'Reference abc-123' : null,
    ),
  );

  testWidgets('with details closed and open', tags: goldenTag, (tester) async {
    await pumpGolden(
      tester,
      state(),
      size: const Size(340, 320),
      disableAnimations: true,
    );
    await expectGolden('error_state');

    await tester.tap(find.text('Details'));
    await tester.pump();
    await expectGolden('error_state_details');
  });

  testWidgets('retry calls back', (tester) async {
    var retries = 0;
    await tester.pumpWidget(
      sewlectTestApp(state(onRetry: () => retries++), disableAnimations: true),
    );

    await tester.tap(find.text('Try again'));

    expect(retries, 1);
  });

  testWidgets('retrying is busy and does not call back', (tester) async {
    var retries = 0;
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      sewlectTestApp(
        state(retrying: true, onRetry: () => retries++),
        disableAnimations: true,
      ),
    );

    await tester.tap(find.text('Try again'));

    expect(retries, 0);
    expect(
      tester
          .getSemantics(
            find
                .descendant(
                  of: find.byType(SewlectPressable).first,
                  matching: find.byType(Semantics),
                )
                .first,
          )
          .getSemanticsData()
          .value,
      'Loading',
    );
    semantics.dispose();
  });

  testWidgets('details toggle the reference', (tester) async {
    await tester.pumpWidget(sewlectTestApp(state(), disableAnimations: true));

    expect(find.text('Reference abc-123'), findsNothing);

    await tester.tap(find.text('Details'));
    await tester.pump();

    expect(find.text('Reference abc-123'), findsOneWidget);
    expect(find.text('Hide'), findsOneWidget);

    await tester.tap(find.text('Hide'));
    await tester.pump();

    expect(find.text('Reference abc-123'), findsNothing);
  });

  testWidgets('without a reference there is no details action', (tester) async {
    await tester.pumpWidget(
      sewlectTestApp(state(withDetails: false), disableAnimations: true),
    );

    expect(find.text('Details'), findsNothing);
  });
}
