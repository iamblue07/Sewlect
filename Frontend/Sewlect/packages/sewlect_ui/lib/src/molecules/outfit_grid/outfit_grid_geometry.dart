import 'dart:ui';

import 'package:sewlect_ui/src/foundations/tokens/outfit_grid_spec.dart';
import 'package:sewlect_ui/src/molecules/outfit_grid/outfit_grid_layout.dart';

final class OutfitGridGeometry {
  const new({required this.tiles, required this.tag, required this.height});

  factory of(
    OutfitGridLayout layout,
    double width,
    OutfitGridSpec spec, {
    bool tagged = true,
  }) {
    final gap = spec.gap;
    final tagWidth = spec.tagSlotWidth;
    final low = spec.lowRowHeight;
    final hero = spec.heroRowHeight;
    final ratio = spec.heroColumnRatio;
    final lead = (width - gap) * ratio / (1 + ratio);
    final side = width - gap - lead;
    final lowRowTop = hero + gap;
    final reserved = tagged ? tagWidth + gap : 0.0;
    final belowTag = tagged ? low + gap : 0.0;
    final beforeTag = width - reserved;
    final pair = (beforeTag - gap) / 2;
    final halfHero = (hero - gap) / 2;
    final heroHeight = hero + gap + low;
    final half = (width - gap) / 2;

    Rect box(double x, double y, double w, double h) =>
        Rect.fromLTWH(x, y, w, h);

    switch (layout) {
      case OutfitGridLayout.hero3:
        return OutfitGridGeometry(
          tiles: [
            box(0, 0, lead, hero),
            box(lead + gap, 0, side, hero),
            box(0, lowRowTop, beforeTag, low),
          ],
          tag: box(width - tagWidth, lowRowTop, tagWidth, low),
          height: heroHeight,
        );
      case OutfitGridLayout.stack3:
        final right = width - tagWidth - gap;
        final upper = (heroHeight - gap) * spec.stackSplit;
        return OutfitGridGeometry(
          tiles: [
            box(tagWidth + gap, 0, right, upper),
            box(tagWidth + gap, upper + gap, right, heroHeight - upper - gap),
            box(0, belowTag, tagWidth, heroHeight - belowTag),
          ],
          tag: box(0, 0, tagWidth, low),
          height: heroHeight,
        );
      case OutfitGridLayout.hero4:
        return OutfitGridGeometry(
          tiles: [
            box(0, 0, lead, hero),
            box(lead + gap, 0, side, hero),
            box(0, lowRowTop, pair, low),
            box(pair + gap, lowRowTop, pair, low),
          ],
          tag: box(width - tagWidth, lowRowTop, tagWidth, low),
          height: heroHeight,
        );
      case OutfitGridLayout.split4:
        return OutfitGridGeometry(
          tiles: [
            box(0, 0, half, hero),
            box(half + gap, 0, half, hero),
            box(reserved, lowRowTop, pair, low),
            box(reserved + pair + gap, lowRowTop, pair, low),
          ],
          tag: box(0, lowRowTop, tagWidth, low),
          height: heroHeight,
        );
      case OutfitGridLayout.cascade5:
        return OutfitGridGeometry(
          tiles: [
            box(0, 0, lead, hero),
            box(lead + gap, 0, side, halfHero),
            box(lead + gap, halfHero + gap, side, halfHero),
            box(0, lowRowTop, pair, low),
            box(pair + gap, lowRowTop, pair, low),
          ],
          tag: box(width - tagWidth, lowRowTop, tagWidth, low),
          height: heroHeight,
        );
      case OutfitGridLayout.ladder5:
        final block = spec.ladderBlockHeight;
        final right = width - tagWidth - gap;
        final stacked = (block - gap) / 2;
        final footTop = block + gap;
        return OutfitGridGeometry(
          tiles: [
            box(0, belowTag, tagWidth, block - belowTag),
            box(tagWidth + gap, 0, right, stacked),
            box(tagWidth + gap, stacked + gap, right, stacked),
            box(0, footTop, half, low),
            box(half + gap, footTop, half, low),
          ],
          tag: box(0, 0, tagWidth, low),
          height: footTop + low,
        );
    }
  }

  final List<Rect> tiles;
  final Rect tag;
  final double height;
}
