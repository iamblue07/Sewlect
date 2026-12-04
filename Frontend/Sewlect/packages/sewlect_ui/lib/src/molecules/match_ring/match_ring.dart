import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_theme.dart';
import 'package:sewlect_ui/src/foundations/tokens/sewlect_duration.dart';
import 'package:sewlect_ui/src/molecules/match_ring/match_ring_tone.dart';

class MatchRing extends StatelessWidget {
  const new({
    required this.percent,
    this.size,
    this.caption,
    this.tone = MatchRingTone.onAcrylic,
    super.key,
  });

  final int percent;
  final double? size;
  final String? caption;
  final MatchRingTone tone;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.matchRing;
    final motion = context.sewlectMotion;
    final colors = theme.colors;
    final caption = this.caption;
    final value = percent.clamp(0, 100);
    final diameter = size ?? spec.tagSize;
    final onAcrylic = tone == MatchRingTone.onAcrylic;
    final numberColor = onAcrylic ? colors.white : colors.azure;

    final ring = TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value / 100),
      duration: motion.duration(SewlectDuration.long),
      curve: motion.curve,
      builder: (context, fraction, child) => CustomPaint(
        painter: _RingPainter(theme: theme, tone: tone, fraction: fraction),
        child: child,
      ),
      child: Center(
        child: SizedBox.square(
          dimension: diameter * spec.innerRatio,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$value',
                style: theme.text.caption.copyWith(color: numberColor),
                textScaler: TextScaler.noScaling,
                maxLines: 1,
              ),
            ),
          ),
        ),
      ),
    );

    return Semantics(
      container: true,
      label: caption == null ? '$value%' : '$value%, $caption',
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(dimension: diameter, child: ring),
            if (caption != null) ...[
              SizedBox(height: spec.captionGap),
              Text(
                caption,
                style: theme.text.caption.copyWith(
                  color: onAcrylic ? colors.white : colors.muted,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const new({required this.theme, required this.tone, required this.fraction});

  final SewlectTheme theme;
  final MatchRingTone tone;
  final double fraction;

  @override
  void paint(Canvas canvas, Size size) {
    final spec = theme.matchRing;
    final colors = theme.colors;
    final onAcrylic = tone == MatchRingTone.onAcrylic;
    final bounds = Offset.zero & size;
    final center = bounds.center;
    final radius = size.shortestSide / 2;
    final disc = Rect.fromCircle(center: center, radius: radius);
    const top = -math.pi / 2;

    canvas
      ..drawCircle(
        center,
        radius,
        Paint()..color = onAcrylic ? spec.acrylicTrack : spec.lightTrack,
      )
      ..drawArc(
        disc,
        top,
        2 * math.pi * fraction,
        true,
        Paint()..color = onAcrylic ? colors.white : colors.azure,
      );

    final tick = Paint()..color = onAcrylic ? spec.acrylicTick : spec.lightTick;
    final step = spec.tickStepDegrees;
    final width = spec.tickWidthDegrees * math.pi / 180;
    for (var angle = step - spec.tickWidthDegrees; angle < 360; angle += step) {
      canvas.drawArc(disc, top + angle * math.pi / 180, width, true, tick);
    }

    canvas.drawCircle(
      center,
      radius * spec.innerRatio,
      Paint()..color = onAcrylic ? colors.azure : colors.white,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.tone != tone ||
      oldDelegate.fraction != fraction ||
      oldDelegate.theme.blurEnabled != theme.blurEnabled;
}
