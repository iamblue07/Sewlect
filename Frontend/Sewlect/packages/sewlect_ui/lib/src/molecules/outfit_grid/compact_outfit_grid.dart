import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/molecules/outfit_grid/compact_outfit_grid_geometry.dart';

class CompactOutfitGrid extends StatelessWidget {
  const new({required this.tiles, super.key});

  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.savedTile;

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final count = math.min(
          tiles.length,
          CompactOutfitGridGeometry.maxTiles,
        );
        if (count == 0) {
          return SizedBox.fromSize(size: size);
        }
        final geometry = CompactOutfitGridGeometry.of(count, size, spec);
        return SizedBox.fromSize(
          size: size,
          child: Stack(
            children: [
              for (final (index, rect) in geometry.tiles.indexed)
                Positioned.fromRect(rect: rect, child: tiles[index]),
              if (geometry.inset case final inset?)
                Positioned.fromRect(
                  rect: inset,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: theme.colors.mist,
                      borderRadius: BorderRadius.circular(
                        theme.radii.smallTile + spec.insetBorderWidth,
                      ),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(spec.insetBorderWidth),
                      child: tiles[count - 1],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
