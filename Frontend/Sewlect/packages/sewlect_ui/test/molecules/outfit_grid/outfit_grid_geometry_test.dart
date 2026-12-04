import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect_ui/sewlect_ui.dart';
import 'package:sewlect_ui/src/molecules/outfit_grid/outfit_grid_geometry.dart';

void main() {
  const spec = OutfitGridSpec();

  for (final layout in OutfitGridLayout.values) {
    for (final width in [320.0, 342.0, 400.0]) {
      group('${layout.name} at $width', () {
        final geometry = OutfitGridGeometry.of(layout, width, spec);
        final bounds = Rect.fromLTWH(0, 0, width, geometry.height);
        final all = [...geometry.tiles, geometry.tag];

        test('has one rect per tile plus the tag slot', () {
          expect(geometry.tiles, hasLength(layout.tileCount));
        });

        test('keeps every rect inside the grid', () {
          for (final rect in all) {
            expect(rect.left, greaterThanOrEqualTo(bounds.left - 0.001));
            expect(rect.top, greaterThanOrEqualTo(bounds.top - 0.001));
            expect(rect.right, lessThanOrEqualTo(bounds.right + 0.001));
            expect(rect.bottom, lessThanOrEqualTo(bounds.bottom + 0.001));
            expect(rect.width, greaterThan(0));
            expect(rect.height, greaterThan(0));
          }
        });

        test('never overlaps two rects', () {
          for (var first = 0; first < all.length; first++) {
            for (var second = first + 1; second < all.length; second++) {
              expect(
                all[first].deflate(0.01).overlaps(all[second]),
                isFalse,
                reason: '$first and $second',
              );
            }
          }
        });

        test('gives the tag its slot size and fills the grid height', () {
          expect(geometry.tag.width, spec.tagSlotWidth);
          expect(geometry.tag.height, spec.lowRowHeight);
          expect(
            all.map((rect) => rect.bottom).reduce((a, b) => a > b ? a : b),
            closeTo(geometry.height, 0.001),
          );
        });
      });
    }
  }

  test('hero3 puts the tag low right and tile 3 beside it', () {
    final geometry = OutfitGridGeometry.of(OutfitGridLayout.hero3, 342, spec);

    expect(geometry.tag.right, 342);
    expect(
      geometry.tiles[2].right,
      closeTo(geometry.tag.left - spec.gap, 0.001),
    );
    expect(geometry.tiles[2].top, geometry.tag.top);
  });

  test('stack3 puts the tag top left', () {
    final geometry = OutfitGridGeometry.of(OutfitGridLayout.stack3, 342, spec);

    expect(geometry.tag.topLeft, Offset.zero);
    expect(
      geometry.tiles[2].top,
      closeTo(geometry.tag.bottom + spec.gap, 0.001),
    );
  });

  test('split4 puts the tag low left', () {
    final geometry = OutfitGridGeometry.of(OutfitGridLayout.split4, 342, spec);

    expect(geometry.tag.left, 0);
    expect(geometry.tag.bottom, closeTo(geometry.height, 0.001));
  });

  test('ladder5 hangs the tag over a tall tile and ends in a wide row', () {
    final geometry = OutfitGridGeometry.of(OutfitGridLayout.ladder5, 342, spec);

    expect(geometry.tag.topLeft, Offset.zero);
    expect(geometry.tiles[0].width, spec.tagSlotWidth);
    expect(geometry.tiles[3].width, closeTo(geometry.tiles[4].width, 0.001));
  });
}
