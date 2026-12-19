import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/pin/pin.dart';
import 'package:sewlect_ui/src/materials/thread/rope_chain.dart';
import 'package:sewlect_ui/src/materials/thread/thread.dart';
import 'package:sewlect_ui/src/molecules/outfit_grid/outfit_grid_geometry.dart';
import 'package:sewlect_ui/src/molecules/outfit_grid/outfit_grid_layout.dart';

class OutfitGrid extends StatefulWidget {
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
  /// changes, the tag's eyelet moves along an arc around the pin and the
  /// thread, a soft chain of beads, trails it: it bows behind the tag, ripples
  /// when the tag turns and settles a moment after it. Null leaves the thread
  /// still.
  final ValueListenable<double>? tagSwing;

  @override
  State<OutfitGrid> createState() => _OutfitGridState();
}

class _OutfitGridState extends State<OutfitGrid>
    with SingleTickerProviderStateMixin {
  final RopeChain _rope = RopeChain();
  late final Ticker _ticker = createTicker(_onTick);
  Duration _lastTick = Duration.zero;

  /// From the pin to the resting eyelet, and how much of the tag's swing the
  /// eyelet follows; both set while building, from the grid's geometry.
  Offset _arm = Offset.zero;
  double _share = 1;

  @override
  void initState() {
    super.initState();
    widget.tagSwing?.addListener(_wake);
  }

  @override
  void didUpdateWidget(OutfitGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tagSwing != widget.tagSwing) {
      oldWidget.tagSwing?.removeListener(_wake);
      widget.tagSwing?.addListener(_wake);
    }
  }

  @override
  void dispose() {
    widget.tagSwing?.removeListener(_wake);
    _ticker.dispose();
    _rope.dispose();
    super.dispose();
  }

  double get _degrees => widget.tagSwing?.value ?? 0;

  /// How far the eyelet has moved along its arc around the pin.
  Offset _moved(double degrees) => _turn(_arm, degrees * _share) - _arm;

  void _wake() {
    if (!_ticker.isActive) {
      _lastTick = Duration.zero;
      _ticker.start();
    }
  }

  void _onTick(Duration elapsed) {
    final seconds = math.min(
      (elapsed - _lastTick).inMicroseconds / Duration.microsecondsPerSecond,
      0.05,
    );
    _lastTick = elapsed;
    final moving = _rope.advance(seconds, _moved(_degrees));
    if (!moving || _rope.steady) {
      // Nothing more to follow until the tag swings again. A steady thread
      // still shows its shape; only the stepping stops.
      _ticker.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.outfitGrid;
    final pinSize = theme.pin.headSize;
    final tag = widget.tag;
    final layout = widget.layout;
    final tiles = widget.tiles;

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
        final swing = widget.tagSwing;
        _arm = eyelet - pin;
        _share = spec.threadSwingShare;

        final tagChild = OverflowBox(
          alignment: Alignment.topCenter,
          minWidth: 0,
          minHeight: 0,
          maxHeight: double.infinity,
          child: tag,
        );

        final Widget tagSlot;
        final Widget thread;
        if (swing == null) {
          tagSlot = Positioned.fromRect(rect: slot, child: tagChild);
          thread = Thread(
            from: pin,
            to: eyelet,
            fromControl: Offset(0, slack),
            toControl: Offset(sway, -slack),
          );
        } else {
          _rope.configure(
            pin: pin,
            eyelet: eyelet,
            fromControl: Offset(0, slack),
            toControl: Offset(sway, -slack),
            waveSpeed: theme.thread.ropeWaveSpeed,
            damping: theme.thread.ropeDamping,
          );
          tagSlot = Positioned.fromRect(
            rect: slot,
            child: ValueListenableBuilder<double>(
              valueListenable: swing,
              child: tagChild,
              builder: (context, degrees, child) =>
                  Transform.translate(offset: _moved(degrees), child: child),
            ),
          );
          thread = RepaintBoundary(child: Thread.rope(chain: _rope));
        }

        return SizedBox(
          width: width,
          height: geometry.height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              ...photos(),
              Positioned.fill(child: IgnorePointer(child: thread)),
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
