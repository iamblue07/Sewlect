import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';
import 'package:sewlect_ui/testing.dart';

import '../../helpers/golden_harness.dart';

void main() {
  const colors = [
    Color(0xFFC9DBFF),
    Color(0xFF6FD3FF),
    Color(0xFF7FA6FF),
    Color(0xFF9DB8E8),
    Color(0xFF2F6BFF),
  ];

  List<Widget> photos(int count) => [
    for (var index = 0; index < count; index++)
      ProductPhoto(
        image: SwatchImage(color: colors[index]),
        fit: ProductPhotoFit.contain,
        fallbackIcon: SewlectIconName.top,
        size: ProductPhotoSize.smallTile,
      ),
  ];

  Widget sized(Widget child) =>
      Center(child: SizedBox(width: 173, child: child));

  Widget tile(int count, {VoidCallback? onPressed}) => sized(
    SavedTile(
      photos: photos(count),
      price: 182,
      semanticLabel: 'Outfit, €182',
      onPressed: onPressed ?? () {},
    ),
  );

  testWidgets('a tap calls back and the tile announces itself', (tester) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    await tester.pumpWidget(
      sewlectTestApp(tile(3, onPressed: () => taps++), disableAnimations: true),
    );

    await tester.tap(find.byType(SavedTile));

    expect(taps, 1);
    expect(find.bySemanticsLabel('Outfit, €182'), findsOneWidget);
    semantics.dispose();
  });

  for (final count in [3, 4, 5]) {
    testWidgets('the compact grid shows all $count pieces', (tester) async {
      await tester.pumpWidget(
        sewlectTestApp(tile(count), disableAnimations: true),
      );

      expect(find.byType(ProductPhoto), findsNWidgets(count));
    });

    testWidgets('golden: compact grid of $count', tags: goldenTag, (
      tester,
    ) async {
      await pumpGolden(
        tester,
        sized(
          AspectRatio(
            aspectRatio: const SavedTileSpec().aspectRatio,
            child: CompactOutfitGrid(tiles: photos(count)),
          ),
        ),
        size: const Size(200, 260),
        disableAnimations: true,
      );

      await expectGolden('compact_outfit_grid_$count');
    });
  }

  testWidgets('golden: saved tile', tags: goldenTag, (tester) async {
    await pumpGolden(
      tester,
      tile(5),
      size: const Size(200, 270),
      disableAnimations: true,
    );

    await expectGolden('saved_tile');
  });

  testWidgets('golden: mini hang tag', tags: goldenTag, (tester) async {
    await pumpGolden(
      tester,
      const Center(child: MiniHangTag(price: 182)),
      size: const Size(120, 60),
      disableAnimations: true,
    );

    await expectGolden('mini_hang_tag');
  });
}
