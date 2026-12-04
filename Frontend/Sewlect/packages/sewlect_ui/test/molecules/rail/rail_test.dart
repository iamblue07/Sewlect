import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';
import 'package:sewlect_ui/testing.dart';

import '../../helpers/golden_harness.dart';

void main() {
  Widget photo(Color color) => ProductPhoto(
    image: SwatchImage(color: color),
    fit: ProductPhotoFit.cover,
    fallbackIcon: SewlectIconName.top,
  );

  RailTile tile({
    Color color = const Color(0xFFC9DBFF),
    String? currentLabel,
    VoidCallback? onPressed,
  }) => RailTile(
    photo: photo(color),
    priceLabel: '€39',
    semanticLabel: 'Linen shirt, €39',
    currentLabel: currentLabel,
    onPressed: onPressed,
  );

  Widget row({required bool tinted}) => RailRow(
    title: 'Top',
    subtitle: 'Relaxed linen shirt',
    priceLabel: '€39',
    tinted: tinted,
    children: [
      const RailBubble(
        label: 'AI',
        semanticLabel: 'AI stylist',
        onPressed: null,
      ),
      tile(currentLabel: 'On look', onPressed: () {}),
      tile(color: const Color(0xFF6FD3FF), onPressed: () {}),
      tile(color: const Color(0xFFEEF4FF), onPressed: () {}),
      tile(color: const Color(0xFF7FA6FF), onPressed: () {}),
      tile(color: const Color(0xFF9DB8E8), onPressed: () {}),
    ],
  );

  testWidgets('stacked rails alternate their tint', tags: goldenTag, (
    tester,
  ) async {
    await pumpGolden(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          row(tinted: false),
          row(tinted: true),
          RailRow(
            title: 'Add outerwear',
            tinted: false,
            children: [
              const RailBubble(
                label: 'AI',
                semanticLabel: 'AI',
                onPressed: null,
              ),
              const RailEmptyTile(
                icon: SewlectIconName.outerwear,
                label: 'Add outerwear',
              ),
              tile(onPressed: () {}),
            ],
          ),
        ],
      ),
      size: const Size(390, 420),
      disableAnimations: true,
    );

    await expectGolden('rail_rows');
  });

  testWidgets('the header shows the role, the name and the price', (
    tester,
  ) async {
    await tester.pumpWidget(
      sewlectTestApp(row(tinted: false), disableAnimations: true),
    );

    expect(find.text('Top'), findsOneWidget);
    expect(find.text('Relaxed linen shirt'), findsOneWidget);
    expect(find.text('€39'), findsWidgets);
  });

  testWidgets('the bubble comes first and scrolls with the row', (
    tester,
  ) async {
    await tester.pumpWidget(
      sewlectTestApp(
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: 390, child: row(tinted: false)),
        ),
        disableAnimations: true,
      ),
    );

    final bubble = tester.getTopLeft(find.byType(RailBubble)).dx;
    final current = tester.getTopLeft(find.byType(RailTile).first).dx;
    expect(bubble, lessThan(current));
    expect(bubble, lessThan(24));

    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(-200, 0),
    );
    await tester.pump();

    expect(tester.getTopLeft(find.byType(RailBubble)).dx, lessThan(bubble));
  });

  testWidgets('a tile calls back and labels the current piece', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      sewlectTestApp(
        SizedBox(
          height: 120,
          child: tile(currentLabel: 'On look', onPressed: () => taps++),
        ),
        disableAnimations: true,
      ),
    );

    expect(find.text('On look'), findsOneWidget);
    expect(find.text('€39'), findsOneWidget);

    await tester.tap(find.byType(RailTile));
    expect(taps, 1);
  });

  testWidgets(
    'the disabled bubble is announced as disabled and is big enough',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        sewlectTestApp(
          const Align(
            alignment: Alignment.topLeft,
            child: RailBubble(
              label: 'AI',
              semanticLabel: 'AI stylist',
              onPressed: null,
            ),
          ),
          disableAnimations: true,
        ),
      );

      expect(
        tester.getSemantics(find.bySemanticsLabel(RegExp('AI stylist'))),
        isSemantics(hasEnabledState: true, isEnabled: false),
      );
      final size = tester.getSize(find.byType(RailBubble));
      expect(size.width, greaterThanOrEqualTo(44));
      expect(size.height, greaterThanOrEqualTo(44));
      semantics.dispose();
    },
  );

  testWidgets('the disabled bubble', tags: goldenTag, (tester) async {
    await pumpGolden(
      tester,
      Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const RailBubble(label: 'AI', semanticLabel: 'AI', onPressed: null),
            const SizedBox(width: 24),
            RailBubble(label: 'AI', semanticLabel: 'AI', onPressed: () {}),
          ],
        ),
      ),
      size: const Size(160, 90),
      disableAnimations: true,
    );

    await expectGolden('rail_bubble');
  });

  testWidgets('an empty slot is a labelled placeholder', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      sewlectTestApp(
        const SizedBox(
          height: 100,
          child: RailEmptyTile(
            icon: SewlectIconName.accessory,
            label: 'Add accessory',
          ),
        ),
        disableAnimations: true,
      ),
    );

    expect(find.bySemanticsLabel('Add accessory'), findsOneWidget);
    semantics.dispose();
  });
}
