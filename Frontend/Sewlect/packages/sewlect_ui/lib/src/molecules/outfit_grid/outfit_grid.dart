import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/pin/pin.dart';
import 'package:sewlect_ui/src/materials/thread/thread.dart';
import 'package:sewlect_ui/src/molecules/outfit_grid/outfit_grid_geometry.dart';
import 'package:sewlect_ui/src/molecules/outfit_grid/outfit_grid_layout.dart';

class OutfitGrid extends StatelessWidget {
  const new({
    required this.layout,
    required this.tiles,
    required Widget this.tag,
    super.key,
  });

  const new untagged({required this.layout, required this.tiles, super.key})
    : tag = null;

  final OutfitGridLayout layout;
  final List<Widget> tiles;
  final Widget? tag;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.outfitGrid;
    final pinSize = theme.pin.headSize;
    final tag = this.tag;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final geometry = OutfitGridGeometry.of(
          layout,
          width,
          spec,
          tagged: tag != null,
        );
        List<Widget> photos() => [
          for (
            var index = 0;
            index < math.min(tiles.length, geometry.tiles.length);
            index++
          )
            Positioned.fromRect(
              rect: geometry.tiles[index],
              child: tiles[index],
            ),
        ];
        if (tag == null) {
          return SizedBox(
            width: width,
            height: geometry.height,
            child: Stack(children: photos()),
          );
        }
        final slot = geometry.tag;
        final eyelet = Offset(
          slot.center.dx,
          slot.top + theme.hangTag.eyeletCenterY,
        );
        final towardRight = slot.center.dx >= width / 2;
        final pinX = math.min(
          math.max(
            eyelet.dx +
                (towardRight ? spec.pinCenterOffsetX : -spec.pinCenterOffsetX),
            pinSize / 2,
          ),
          width - pinSize / 2,
        );
        final pin = Offset(pinX, -theme.spacing.cardPadding);
        final slack = (eyelet.dy - pin.dy) * spec.threadSlack;
        final sway = eyelet.dx >= pin.dx ? spec.threadSway : -spec.threadSway;

        return SizedBox(
          width: width,
          height: geometry.height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              ...photos(),
              Positioned.fill(
                child: IgnorePointer(
                  child: Thread(
                    from: pin,
                    to: eyelet,
                    fromControl: Offset(0, slack),
                    toControl: Offset(sway, -slack),
                  ),
                ),
              ),
              Positioned.fromRect(
                rect: slot,
                child: OverflowBox(
                  alignment: Alignment.topCenter,
                  minWidth: 0,
                  minHeight: 0,
                  maxHeight: double.infinity,
                  child: tag,
                ),
              ),
              Positioned(
                left: pin.dx - pinSize / 2,
                top: pin.dy - pinSize / 2,
                child: const IgnorePointer(child: Pin()),
              ),
            ],
          ),
        );
      },
    );
  }
}
