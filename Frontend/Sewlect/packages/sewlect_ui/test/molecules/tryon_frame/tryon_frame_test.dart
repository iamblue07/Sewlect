import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';
import 'package:sewlect_ui/testing.dart';

import '../../helpers/golden_harness.dart';

void main() {
  const size = Size(374, 480);

  Widget frame({bool compare = true}) => Center(
    child: SizedBox(
      width: 300,
      height: 420,
      child: TryonFrame(
        image: const SwatchImage(color: Color(0xFF7FA6FF)),
        semanticLabel: 'Result',
        compareImage: compare
            ? const SwatchImage(color: Color(0xFFC9DBFF))
            : null,
        compareSemanticLabel: compare ? 'Photo' : null,
      ),
    ),
  );

  testWidgets('frames the image beside a tape', tags: goldenTag, (
    tester,
  ) async {
    await pumpGolden(tester, frame(), size: size, disableAnimations: true);

    expect(find.byType(MeasuringTape), findsOneWidget);
    expect(find.bySemanticsLabel('Result'), findsOneWidget);
    await expectGolden('tryon_frame');
  });

  testWidgets('holding shows the other image', tags: goldenTag, (tester) async {
    await pumpGolden(tester, frame(), size: size, disableAnimations: true);

    final press = await tester.startGesture(
      tester.getCenter(find.byType(TryonFrame)),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await settleAssets(tester);

    expect(find.bySemanticsLabel('Photo'), findsOneWidget);
    await expectGolden('tryon_frame_compare');

    await press.up();
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Result'), findsOneWidget);
  });

  testWidgets('a failing image is reported once', (tester) async {
    var reports = 0;
    await pumpGolden(
      tester,
      Center(
        child: SizedBox(
          width: 300,
          height: 420,
          child: TryonFrame(
            image: const FailingImage(),
            semanticLabel: 'Result',
            onImageError: () => reports++,
          ),
        ),
      ),
      size: size,
      disableAnimations: true,
    );
    await tester.pump();

    expect(reports, 1);
  });
}
