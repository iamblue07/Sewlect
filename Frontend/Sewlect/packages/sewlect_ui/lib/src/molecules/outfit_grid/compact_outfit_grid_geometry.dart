import 'dart:ui';

import 'package:sewlect_ui/src/foundations/tokens/saved_tile_spec.dart';

final class CompactOutfitGridGeometry {
  const new({required this.tiles, this.inset});

  factory of(int count, Size size, SavedTileSpec spec) {
    final gap = spec.photoGap;
    final width = size.width;
    final height = size.height;
    final column = (width - gap) / 2;
    final row = (height - gap) / 2;
    final lead = (width - gap) * spec.leadRatio / (1 + spec.leadRatio);
    final side = width - gap - lead;

    Rect box(double x, double y, double w, double h) =>
        Rect.fromLTWH(x, y, w, h);

    final quad = [
      box(0, 0, column, row),
      box(column + gap, 0, column, row),
      box(0, row + gap, column, row),
      box(column + gap, row + gap, column, row),
    ];

    switch (count) {
      case 1:
        return CompactOutfitGridGeometry(tiles: [box(0, 0, width, height)]);
      case 2:
        return CompactOutfitGridGeometry(
          tiles: [
            box(0, 0, column, height),
            box(column + gap, 0, column, height),
          ],
        );
      case 3:
        return CompactOutfitGridGeometry(
          tiles: [
            box(0, 0, lead, height),
            box(lead + gap, 0, side, row),
            box(lead + gap, row + gap, side, row),
          ],
        );
      case 4:
        return CompactOutfitGridGeometry(tiles: quad);
      default:
        final inset = width * spec.insetWidthFactor;
        return CompactOutfitGridGeometry(
          tiles: quad,
          inset: Rect.fromCenter(
            center: Offset(width / 2, height / 2),
            width: inset,
            height: inset / spec.insetAspectRatio,
          ),
        );
    }
  }

  static const maxTiles = 5;

  final List<Rect> tiles;
  final Rect? inset;
}
