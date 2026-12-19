import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';
import 'package:sewlect_ui/testing.dart';

import '../../helpers/golden_harness.dart';

void main() {
  const colors = SewlectColors();
  const spacing = SewlectSpacing();
  const radii = SewlectRadii();

  final palette = [
    colors.mist,
    colors.cyanLight,
    colors.ice,
    const Color(0xFF7FA6FF),
    const Color(0xFF9DB8E8),
  ];
  const fits = [
    ProductPhotoFit.cover,
    ProductPhotoFit.cover,
    ProductPhotoFit.cover,
    ProductPhotoFit.contain,
    ProductPhotoFit.contain,
  ];

  Widget grid(OutfitGridLayout layout, {int? tiles}) => Align(
    alignment: Alignment.topCenter,
    child: Padding(
      padding: EdgeInsets.all(spacing.screenGutter),
      child: GlassSurface(
        radius: radii.card,
        padding: EdgeInsets.all(spacing.cardPadding),
        child: OutfitGrid(
          layout: layout,
          tiles: [
            for (var index = 0; index < (tiles ?? layout.tileCount); index++)
              ProductPhoto(
                image: SwatchImage(color: palette[index % palette.length]),
                fit: fits[index % fits.length],
                fallbackIcon: SewlectIconName.top,
                fallbackLabel: 'Piece ${index + 1}',
              ),
          ],
          tag: const HangTag(
            price: 187,
            percent: 88,
            caption: 'match · 4 pieces',
          ),
        ),
      ),
    ),
  );

  for (final layout in OutfitGridLayout.values) {
    testWidgets('${layout.name} with its tag', tags: goldenTag, (tester) async {
      await pumpGolden(
        tester,
        grid(layout),
        size: const Size(374, 580),
        disableAnimations: true,
      );

      await expectGolden('outfit_grid_${layout.name}');
    });
  }

  testWidgets('without a tag the reserved slot is filled', tags: goldenTag, (
    tester,
  ) async {
    await pumpGolden(
      tester,
      Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: EdgeInsets.all(spacing.screenGutter),
          child: OutfitGrid.untagged(
            layout: OutfitGridLayout.hero3,
            tiles: [
              for (var index = 0; index < 3; index++)
                ProductPhoto(
                  image: SwatchImage(color: palette[index]),
                  fit: fits[index],
                  fallbackIcon: SewlectIconName.top,
                ),
            ],
          ),
        ),
      ),
      size: const Size(374, 580),
      disableAnimations: true,
    );

    expect(find.byType(HangTag), findsNothing);
    await expectGolden('outfit_grid_untagged');
  });

  testWidgets('extra tiles are dropped', (tester) async {
    await pumpGolden(
      tester,
      grid(OutfitGridLayout.cascade5, tiles: 7),
      size: const Size(374, 580),
      disableAnimations: true,
    );

    expect(find.byType(ProductPhoto), findsNWidgets(5));
  });

  testWidgets('missing tiles leave their slots empty', (tester) async {
    await pumpGolden(
      tester,
      grid(OutfitGridLayout.hero3, tiles: 2),
      size: const Size(374, 580),
      disableAnimations: true,
    );

    expect(find.byType(ProductPhoto), findsNWidgets(2));
    expect(find.byType(HangTag), findsOneWidget);
  });

  Widget swingingGrid(ValueListenable<double> swing) => Align(
    alignment: Alignment.topCenter,
    child: Padding(
      padding: EdgeInsets.all(spacing.screenGutter),
      child: OutfitGrid(
        layout: OutfitGridLayout.hero3,
        tagSwing: swing,
        tiles: [
          for (var index = 0; index < 3; index++)
            ProductPhoto(
              image: SwatchImage(color: palette[index]),
              fit: fits[index],
              fallbackIcon: SewlectIconName.top,
            ),
        ],
        tag: const HangTag(price: 187, caption: '3 pieces', swing: false),
      ),
    ),
  );

  testWidgets('the tag follows the swing around the pin', (tester) async {
    final swing = ValueNotifier<double>(0);
    addTearDown(swing.dispose);
    await pumpGolden(
      tester,
      swingingGrid(swing),
      size: const Size(374, 580),
      disableAnimations: true,
    );
    final atRest = tester.getTopLeft(find.byType(HangTag));

    swing.value = 5;
    await tester.pump();
    final swungRight = tester.getTopLeft(find.byType(HangTag));
    swing.value = -5;
    await tester.pump();
    final swungLeft = tester.getTopLeft(find.byType(HangTag));

    // Hanging from the pin above it, a tag swung clockwise moves left and a
    // tag swung the other way moves right.
    expect(swungRight.dx, lessThan(atRest.dx));
    expect(swungLeft.dx, greaterThan(atRest.dx));
  });

  testWidgets('the thread trails the tag through a swing', tags: goldenTag, (
    tester,
  ) async {
    final controller = HangTagController();
    addTearDown(controller.dispose);
    await pumpGolden(
      tester,
      Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: EdgeInsets.all(spacing.screenGutter),
          child: OutfitGrid(
            layout: OutfitGridLayout.hero3,
            tagSwing: controller.swingDegrees,
            tiles: [
              for (var index = 0; index < 3; index++)
                ProductPhoto(
                  image: SwatchImage(color: palette[index]),
                  fit: fits[index],
                  fallbackIcon: SewlectIconName.top,
                ),
            ],
            tag: HangTag(
              price: 187,
              caption: '3 pieces',
              swing: false,
              controller: controller,
            ),
          ),
        ),
      ),
      size: const Size(374, 580),
    );

    controller.push(9);
    // The first frame only starts the clock.
    await tester.pump();
    var elapsed = 0;
    for (final at in [180, 420, 700]) {
      await tester.pump(Duration(milliseconds: at - elapsed));
      elapsed = at;
      await expectGolden('outfit_grid_swing_$at');
    }
    await tester.pumpAndSettle();
  });

  testWidgets('the thread rests exactly again after the swing', (tester) async {
    final controller = HangTagController();
    addTearDown(controller.dispose);
    Widget page() => Align(
      alignment: Alignment.topCenter,
      child: OutfitGrid(
        layout: OutfitGridLayout.hero3,
        tagSwing: controller.swingDegrees,
        tiles: [
          for (var index = 0; index < 3; index++)
            ProductPhoto(
              image: SwatchImage(color: palette[index]),
              fit: fits[index],
              fallbackIcon: SewlectIconName.top,
            ),
        ],
        tag: HangTag(
          price: 187,
          caption: '3 pieces',
          swing: false,
          controller: controller,
        ),
      ),
    );
    await pumpGolden(tester, page(), size: const Size(374, 580));
    final atRest = tester.getTopLeft(find.byType(HangTag));

    controller.push(9);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.getTopLeft(find.byType(HangTag)), isNot(atRest));
    await tester.pumpAndSettle();

    // The swing ends within a thousandth of a degree of its rest.
    expect(
      (tester.getTopLeft(find.byType(HangTag)) - atRest).distance,
      lessThan(0.01),
    );
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('the tag is still when it reports no swing', (tester) async {
    final swing = ValueNotifier<double>(0);
    addTearDown(swing.dispose);
    await pumpGolden(
      tester,
      swingingGrid(swing),
      size: const Size(374, 580),
      disableAnimations: true,
    );
    final atRest = tester.getTopLeft(find.byType(HangTag));

    await tester.pump();

    expect(tester.getTopLeft(find.byType(HangTag)), atRest);
  });

  testWidgets('the tag sits inside its slot', (tester) async {
    await pumpGolden(
      tester,
      grid(OutfitGridLayout.hero3),
      size: const Size(374, 580),
      disableAnimations: true,
    );

    final gridRect = tester.getRect(find.byType(OutfitGrid));
    final tagRect = tester.getRect(find.byType(HangTag));

    expect(tagRect.right, lessThanOrEqualTo(gridRect.right));
    expect(tagRect.bottom, lessThanOrEqualTo(gridRect.bottom));
    expect(tagRect.width, const HangTagSpec().width);
  });
}
