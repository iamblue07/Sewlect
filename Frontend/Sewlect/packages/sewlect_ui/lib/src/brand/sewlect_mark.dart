import 'dart:math' as math;
import 'dart:ui' show PointMode;

import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/brand/sewlect_mark_variant.dart';
import 'package:sewlect_ui/src/brand/tape_mark_geometry.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_theme.dart';

/// The Sewlect mark: a tape measure bent into an S, with its ticks on the
/// outer edge of each bowl and the metal end hook at the tail.
///
/// Below the brand spec's detail size the short ticks drop out and only the
/// long ones remain, so the tape stays legible at the minimum size.
///
/// [glint] runs a light along the tape from the hook to the head once. At 0 and
/// at 1 the mark is exactly the still one.
class SewlectMark extends StatelessWidget {
  const new({
    required this.size,
    this.variant = SewlectMarkVariant.light,
    this.tile = true,
    this.glint,
    super.key,
  }) : monochrome = null;

  const new monochrome({required this.size, required Color color, super.key})
    : variant = SewlectMarkVariant.light,
      tile = false,
      glint = null,
      monochrome = color;

  final double size;
  final SewlectMarkVariant variant;
  final bool tile;
  final Color? monochrome;
  final Animation<double>? glint;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    assert(
      size >= theme.brand.markMinSize,
      'The mark is never drawn below its minimum size.',
    );
    return Semantics(
      label: 'Sewlect',
      image: true,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _MarkPainter(
            theme: theme,
            palette: _palette(theme),
            tile: tile,
            detailed: size >= theme.brand.markDetailSize,
            glint: glint,
          ),
        ),
      ),
    );
  }

  _MarkPalette _palette(SewlectTheme theme) {
    final colors = theme.colors;
    final gradients = theme.gradients;
    if (monochrome case final color?) {
      return _MarkPalette(stroke: color, tick: null, hook: color);
    }
    return switch (variant) {
      SewlectMarkVariant.light => _MarkPalette(
        tileColor: colors.white,
        strokeGradient: gradients.markStroke,
        tick: colors.white,
        hook: colors.deepBlue,
      ),
      SewlectMarkVariant.onGradient => _MarkPalette(
        tileGradient: gradients.markTile,
        stroke: colors.white,
        tick: colors.azure,
        hook: colors.white,
      ),
      SewlectMarkVariant.deep => _MarkPalette(
        tileColor: colors.deepBlue,
        stroke: colors.cyanLight,
        tick: colors.deepBlue,
        hook: colors.cyanLight,
      ),
    };
  }
}

final class _MarkPalette {
  const new({
    required this.tick,
    required this.hook,
    this.tileColor,
    this.tileGradient,
    this.stroke,
    this.strokeGradient,
  });

  final Color? tileColor;
  final Gradient? tileGradient;
  final Color? stroke;
  final Gradient? strokeGradient;
  final Color? tick;
  final Color hook;
}

class _MarkPainter extends CustomPainter {
  new({
    required this.theme,
    required this.palette,
    required this.tile,
    required this.detailed,
    required this.glint,
  }) : super(repaint: glint);

  final SewlectTheme theme;
  final _MarkPalette palette;
  final bool tile;
  final bool detailed;
  final Animation<double>? glint;

  @override
  void paint(Canvas canvas, Size size) {
    final brand = theme.brand;
    final geometry = tapeMarkGeometryOf(brand);
    final units = brand.markUnits;
    final scale = size.width / units;
    final box = Rect.fromLTWH(0, 0, units, units);
    final progress = glint?.value ?? 0;
    final moving = progress > 0 && progress < 1;

    canvas
      ..saveLayer(Offset.zero & size, Paint())
      ..scale(scale);

    if (tile) {
      final tilePaint = Paint();
      if (palette.tileGradient case final gradient?) {
        tilePaint.shader = gradient.createShader(box);
      } else if (palette.tileColor case final color?) {
        tilePaint.color = color;
      }
      canvas.drawRRect(
        RRect.fromRectAndRadius(box, Radius.circular(brand.markTileRadius)),
        tilePaint,
      );
    }

    final path = geometry.centreline;
    final tickPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = detailed ? brand.markTickWidth : brand.markTickWidth * 1.5
      ..color = palette.tick ?? theme.colors.transparent
      ..blendMode = palette.tick == null ? BlendMode.clear : BlendMode.srcOver;
    final ticks = <Offset>[
      for (final tick in geometry.ticks)
        if (detailed || tick.long) ...[tick.from, tick.to],
    ];

    canvas
      ..drawPath(
        path,
        _fill(path.getBounds())
          ..style = PaintingStyle.stroke
          ..strokeWidth = brand.markStrokeWidth,
      )
      ..drawPoints(PointMode.lines, ticks, tickPaint);

    if (moving) {
      _paintGlint(canvas, geometry, progress);
    }

    final swing = moving ? _swing(brand.markHookSwing, progress) : 0.0;
    canvas
      ..drawPath(geometry.hook(swing: swing), Paint()..color = palette.hook)
      ..restore();
  }

  /// A tiny tick of motion once the glint has left the hook: it starts and
  /// ends at rest.
  double _swing(double amplitude, double progress) =>
      amplitude * math.sin(progress * math.pi * 4) * (1 - progress);

  /// A soft light along the band, from the hook (at 0) to the head (at 1). Its
  /// strength rises and falls so the first and last frames are the still mark.
  void _paintGlint(Canvas canvas, TapeMarkGeometry geometry, double progress) {
    const slices = 9;
    final brand = theme.brand;
    final travel = Curves.easeInOut.transform(progress);
    final centre = 1 - travel;
    final reach = brand.markGlintWidth / geometry.length;
    final strength = math.sin(progress * math.pi);
    for (var index = 0; index < slices; index++) {
      final offset = (index - (slices - 1) / 2) / ((slices - 1) / 2);
      final alpha = strength * 0.7 * math.pow(1 - offset.abs(), 2);
      if (alpha <= 0.01) {
        continue;
      }
      final from = centre + offset * reach / 2 - reach / (slices * 2);
      final to = centre + offset * reach / 2 + reach / (slices * 2);
      canvas.drawPath(
        geometry.slice(from, to),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = brand.markStrokeWidth - 0.8
          ..color = const Color(0xFFFFFFFF).withValues(alpha: alpha),
      );
    }
  }

  Paint _fill(Rect bounds) {
    final paint = Paint();
    if (palette.strokeGradient case final gradient?) {
      paint.shader = gradient.createShader(bounds);
    } else if (palette.stroke case final color?) {
      paint.color = color;
    }
    return paint;
  }

  @override
  bool shouldRepaint(_MarkPainter oldDelegate) =>
      oldDelegate.palette != palette ||
      oldDelegate.tile != tile ||
      oldDelegate.detailed != detailed ||
      oldDelegate.glint != glint;
}
