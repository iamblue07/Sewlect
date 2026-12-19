import 'dart:math' as math;

import 'package:flutter/foundation.dart';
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
    this.tagSwing,
    super.key,
  });

  const new untagged({required this.layout, required this.tiles, super.key})
    : tag = null,
      tagSwing = null;

  final OutfitGridLayout layout;
  final List<Widget> tiles;
  final Widget? tag;

  /// The tag's swing in degrees (a `HangTagController.swingDegrees`). While it
  /// changes, the thread swings from the pin and the tag's eyelet follows it,
  /// as if the tag hung from a rope. Null leaves the thread still.
  final ValueListenable<double>? tagSwing;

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
        final swing = tagSwing;

        /// How far the eyelet has moved along its arc around the pin.
        Offset moved(double degrees) =>
            _turn(eyelet - pin, degrees * spec.threadSwingShare) +
            pin -
            eyelet;

        Widget thread(double degrees) {
          final turn = degrees * spec.threadSwingShare;
          return Thread(
            from: pin,
            to: eyelet + moved(degrees),
            fromControl: _turn(Offset(0, slack), turn),
            toControl: _turn(Offset(sway, -slack), turn),
          );
        }

        final tagSlot = Positioned.fromRect(
          rect: slot,
          child: swing == null
              ? OverflowBox(
                  alignment: Alignment.topCenter,
                  minWidth: 0,
                  minHeight: 0,
                  maxHeight: double.infinity,
                  child: tag,
                )
              : ValueListenableBuilder<double>(
                  valueListenable: swing,
                  child: OverflowBox(
                    alignment: Alignment.topCenter,
                    minWidth: 0,
                    minHeight: 0,
                    maxHeight: double.infinity,
                    child: tag,
                  ),
                  builder: (context, degrees, child) =>
                      Transform.translate(offset: moved(degrees), child: child),
                ),
        );

        return SizedBox(
          width: width,
          height: geometry.height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              ...photos(),
              Positioned.fill(
                child: IgnorePointer(
                  child: swing == null
                      ? thread(0)
                      : RepaintBoundary(
                          child: ValueListenableBuilder<double>(
                            valueListenable: swing,
                            builder: (context, degrees, _) => thread(degrees),
                          ),
                        ),
                ),
              ),
              tagSlot,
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

/// `vector` turned clockwise on the screen by `degrees`.
Offset _turn(Offset vector, double degrees) {
  final angle = degrees * math.pi / 180;
  final cos = math.cos(angle);
  final sin = math.sin(angle);
  return Offset(
    vector.dx * cos - vector.dy * sin,
    vector.dx * sin + vector.dy * cos,
  );
}
