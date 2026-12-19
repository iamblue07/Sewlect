import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/atoms/price/sewlect_price.dart';
import 'package:sewlect_ui/src/atoms/price/sewlect_price_size.dart';
import 'package:sewlect_ui/src/atoms/price/sewlect_price_tone.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_theme.dart';
import 'package:sewlect_ui/src/foundations/tokens/hang_tag_spec.dart';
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

  /// How the tag itself is tilted. The tag hangs from its eyelet like a small
  /// pendulum of its own, so it follows the swing of what it hangs from a
  /// little late and a little over: it flicks at the end of each swing.
  late final ValueNotifier<double> _tilt = ValueNotifier(widget.rotation);
  double _tiltRate = 0;
  Duration _lastElapsed = Duration.zero;
  HangTagSpec _spec = const HangTagSpec();

  /// Off while the rest angle is reset during a build, so nothing listening to
  /// the swing is told to rebuild in the middle of one.
  bool _reporting = true;

  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_onControllerPush);
    _angle.addListener(_reportSwing);
    _angle.addListener(_followSwing);
  }

  void _followSwing() {
    final target = _angle.value;
    if (!_angle.isAnimating) {
      _tilt.value = target;
      _tiltRate = 0;
      _lastElapsed = Duration.zero;
      return;
    }
    final elapsed = _angle.lastElapsedDuration ?? Duration.zero;
    // A swing pushed again while it moves starts counting from zero.
    final passed = elapsed >= _lastElapsed ? elapsed - _lastElapsed : elapsed;
    _lastElapsed = elapsed;
    var remaining = math.min(
      passed.inMicroseconds / Duration.microsecondsPerSecond,
      0.05,
    );
    final frequency = _spec.hingeFrequency;
    final damping = 2 * _spec.hingeDamping * frequency;
    var tilt = _tilt.value;
    while (remaining > 0) {
      final step = math.min(remaining, 1 / 240);
      remaining -= step;
      _tiltRate +=
          (-frequency * frequency * (tilt - target) - damping * _tiltRate) *
          step;
      tilt += _tiltRate * step;
    }
    _tilt.value = tilt;
  }

  void _reportSwing() {
    if (!_reporting) {
      return;
    }
    // A swing that starts while the tree is being built is reported right
    // after, since the thread listening to it can't be rebuilt in the middle.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          widget.controller?.swing = _angle.value - widget.rotation;
        }
      });
      return;
    }
    widget.controller?.swing = _angle.value - widget.rotation;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _spec = context.sewlect.hangTag;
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
      _reporting = false;
      _angle.value = widget.rotation;
      _reporting = true;
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onControllerPush);
    _angle.removeListener(_reportSwing);
    _angle.removeListener(_followSwing);
    _angle.dispose();
    _tilt.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.hangTag;
    final percent = widget.percent;
    const outline = HangTag.outline;

    // The tag is a label of a set width, so its text grows with the person's
    // setting only so far; the card's spoken summary carries the same facts.
    final content = MediaQuery.withClampedTextScaling(
      maxScaleFactor: spec.maxTextScale,
      child: Padding(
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
            _RingAndCaption(percent: percent, caption: widget.caption),
          ],
        ),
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
      animation: _tilt,
      builder: (context, child) => Transform.rotate(
        angle: _tilt.value * math.pi / 180,
        alignment: Alignment.topCenter,
        origin: Offset(0, spec.eyeletCenterY),
        child: child,
      ),
      child: tag,
    );
  }
}

/// The match ring with the caption beside it. When the caption doesn't fit in
/// two lines beside the ring (a larger text, a longer language) the ring goes
/// above it instead, so a word is never broken in two or cut off.
class _RingAndCaption extends StatelessWidget {
  const new({required this.percent, required this.caption});

  final int? percent;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.hangTag;
    final style = theme.text.caption.copyWith(color: theme.colors.white);
    final text = Text(
      caption,
      style: style,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
    final percent = this.percent;
    if (percent == null) {
      return text;
    }
    final ring = MatchRing(percent: percent);

    return LayoutBuilder(
      builder: (context, constraints) {
        final beside =
            constraints.maxWidth -
            theme.matchRing.tagSize -
            spec.ringCaptionGap;
        if (_fitsBeside(context, style, beside)) {
          return Row(
            children: [
              ring,
              SizedBox(width: spec.ringCaptionGap),
              Expanded(child: text),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ring,
            SizedBox(height: spec.ringCaptionGap),
            text,
          ],
        );
      },
    );
  }

  /// Whether the whole caption fits in two lines of [width], with every word
  /// whole.
  bool _fitsBeside(BuildContext context, TextStyle style, double width) {
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final painter = TextPainter(
      text: TextSpan(text: caption, style: style),
      textScaler: scaler,
      textDirection: direction,
      maxLines: 2,
    )..layout(maxWidth: math.max(width, 0));
    final fits = !painter.didExceedMaxLines;
    painter.dispose();
    if (!fits) {
      return false;
    }
    for (final word in caption.split(RegExp(r'\s+'))) {
      final wordPainter = TextPainter(
        text: TextSpan(text: word, style: style),
        textScaler: scaler,
        textDirection: direction,
      )..layout();
      final whole = wordPainter.width <= width;
      wordPainter.dispose();
      if (!whole) {
        return false;
      }
    }
    return true;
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
