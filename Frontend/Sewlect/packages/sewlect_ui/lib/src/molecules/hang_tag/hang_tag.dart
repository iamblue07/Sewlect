import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/atoms/price/sewlect_price.dart';
import 'package:sewlect_ui/src/atoms/price/sewlect_price_size.dart';
import 'package:sewlect_ui/src/atoms/price/sewlect_price_tone.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_theme.dart';
import 'package:sewlect_ui/src/materials/stitch/dashed_path_painter.dart';
import 'package:sewlect_ui/src/materials/surface/outline_shadow_painter.dart';
import 'package:sewlect_ui/src/materials/surface/outline_surface_painter.dart';
import 'package:sewlect_ui/src/molecules/hang_tag/hang_tag_controller.dart';
import 'package:sewlect_ui/src/molecules/hang_tag/hang_tag_outline.dart';
import 'package:sewlect_ui/src/molecules/match_ring/match_ring.dart';

class HangTag extends StatefulWidget {
  const new({
    required this.price,
    required this.caption,
    this.percent,
    this.rotation = 0,
    this.swing = true,
    this.controller,
    super.key,
  });

  final num price;
  final String caption;
  final int? percent;
  final double rotation;
  final bool swing;
  final HangTagController? controller;

  static const outline = HangTagOutline();

  @override
  State<HangTag> createState() => _HangTagState();
}

class _HangTagState extends State<HangTag> with SingleTickerProviderStateMixin {
  late final AnimationController _angle = AnimationController.unbounded(
    vsync: this,
    value: widget.rotation,
  );
  bool _swung = false;

  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_onControllerPush);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _swingIfAsked();
  }

  void _swingIfAsked() {
    if (_swung || !widget.swing) {
      return;
    }
    _swung = true;
    _push(context.sewlect.motion.tagFirstViewPeak);
  }

  void _onControllerPush() => _push(widget.controller!.lastPeak);

  void _push(double peakDegrees) {
    final motion = context.sewlectMotion;
    if (motion.reduced) {
      return;
    }
    final velocity =
        motion.pendulumVelocityForPeak(peakDegrees) +
        (_angle.isAnimating ? _angle.velocity : 0);
    _angle.animateWith(
      motion.pendulum(
        rest: widget.rotation,
        from: _angle.value,
        velocity: velocity,
      ),
    );
  }

  @override
  void didUpdateWidget(HangTag oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_onControllerPush);
      widget.controller?.addListener(_onControllerPush);
    }
    _swingIfAsked();
    if (oldWidget.rotation != widget.rotation && !_angle.isAnimating) {
      _angle.value = widget.rotation;
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onControllerPush);
    _angle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.hangTag;
    final percent = widget.percent;
    const outline = HangTag.outline;

    final content = Padding(
      padding: EdgeInsets.fromLTRB(
        spec.horizontalPadding,
        spec.topPadding,
        spec.horizontalPadding,
        spec.bottomPadding,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: SewlectPrice(
              widget.price,
              size: SewlectPriceSize.large,
              tone: SewlectPriceTone.onGradient,
            ),
          ),
          SizedBox(height: spec.priceRingGap),
          Row(
            children: [
              if (percent != null) ...[
                MatchRing(percent: percent),
                SizedBox(width: spec.ringCaptionGap),
              ],
              Expanded(
                child: Text(
                  widget.caption,
                  style: theme.text.caption.copyWith(color: theme.colors.white),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );

    final tag = SizedBox(
      width: spec.width,
      child: CustomPaint(
        painter: OutlineShadowPainter(
          outline: outline,
          shadows: [theme.shadows.acrylic],
        ),
        child: CustomPaint(
          painter: OutlineSurfacePainter(
            outline: outline,
            gradient: theme.gradients.acrylic,
            insetShadows: [spec.highlight],
          ),
          foregroundPainter: _TrimPainter(theme),
          child: MergeSemantics(child: content),
        ),
      ),
    );

    return AnimatedBuilder(
      animation: _angle,
      builder: (context, child) => Transform.rotate(
        angle: _angle.value * math.pi / 180,
        alignment: Alignment.topCenter,
        origin: Offset(0, spec.eyeletCenterY),
        child: child,
      ),
      child: tag,
    );
  }
}

class _TrimPainter extends CustomPainter {
  const new(this.theme);

  final SewlectTheme theme;

  @override
  void paint(Canvas canvas, Size size) {
    final spec = theme.hangTag;
    final stitch = theme.stitch;
    final colors = theme.colors;

    DashedPathPainter(
      pathFor: (size) => Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(
              spec.stitchInset,
              spec.stitchTop,
              size.width - spec.stitchInset,
              size.height - spec.stitchInset,
            ),
            Radius.circular(spec.stitchRadius),
          ),
        ),
      color: colors.white.withValues(alpha: theme.acrylic.stitchOpacity),
      strokeWidth: stitch.fineWidth,
      dash: stitch.dash,
      gap: stitch.gap,
    ).paint(canvas, size);

    final center = Offset(size.width / 2, spec.eyeletCenterY);
    final core = spec.eyeletDiameter / 2;
    final halo = core + spec.eyeletHaloWidth;
    canvas
      ..drawCircle(
        center,
        halo + spec.eyeletRimWidth,
        Paint()..color = spec.eyeletRim,
      )
      ..drawCircle(center, halo, Paint()..color = spec.eyeletHalo)
      ..drawCircle(center, core, Paint()..color = colors.canvas);
  }

  @override
  bool shouldRepaint(_TrimPainter oldDelegate) => false;
}
