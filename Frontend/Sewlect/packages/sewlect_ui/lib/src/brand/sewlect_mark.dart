import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/brand/sewlect_mark_variant.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_theme.dart';
import 'package:sewlect_ui/src/materials/stitch/dashed_path.dart';

class SewlectMark extends StatelessWidget {
  const new({
    required this.size,
    this.variant = SewlectMarkVariant.light,
    this.tile = true,
    super.key,
  }) : monochrome = null;

  const new monochrome({required this.size, required Color color, super.key})
    : variant = SewlectMarkVariant.light,
      tile = false,
      monochrome = color;

  final double size;
  final SewlectMarkVariant variant;
  final bool tile;
  final Color? monochrome;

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
          ),
        ),
      ),
    );
  }

  _MarkPalette _palette(SewlectTheme theme) {
    final colors = theme.colors;
    final gradients = theme.gradients;
    if (monochrome case final color?) {
      return _MarkPalette(stroke: color, tick: null);
    }
    return switch (variant) {
      SewlectMarkVariant.light => _MarkPalette(
        tileColor: colors.white,
        strokeGradient: gradients.markStroke,
        tick: colors.white,
      ),
      SewlectMarkVariant.onGradient => _MarkPalette(
        tileGradient: gradients.markTile,
        stroke: colors.white,
        tick: colors.azure,
      ),
      SewlectMarkVariant.deep => _MarkPalette(
        tileColor: colors.deepBlue,
        stroke: colors.cyanLight,
        tick: colors.deepBlue,
      ),
    };
  }
}

final class _MarkPalette {
  const new({
    required this.tick,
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
}

class _MarkPainter extends CustomPainter {
  const new({required this.theme, required this.palette, required this.tile});

  final SewlectTheme theme;
  final _MarkPalette palette;
  final bool tile;

  @override
  void paint(Canvas canvas, Size size) {
    final brand = theme.brand;
    final units = brand.markUnits;
    final scale = size.width / units;
    final box = Rect.fromLTWH(0, 0, units, units);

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

    final path = brand.markPath;
    final dot = Rect.fromCircle(
      center: brand.markDotCenter,
      radius: brand.markDotRadius,
    );
    canvas
      ..drawPath(
        path,
        _fill(path.getBounds())
          ..style = PaintingStyle.stroke
          ..strokeWidth = brand.markStrokeWidth,
      )
      ..drawPath(
        dashedPath(path, dash: brand.markTickDash, gap: brand.markTickGap),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = brand.markTickWidth
          ..color = palette.tick ?? theme.colors.transparent
          ..blendMode = palette.tick == null
              ? BlendMode.clear
              : BlendMode.srcOver,
      )
      ..drawOval(dot, _fill(dot))
      ..restore();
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
      oldDelegate.palette != palette || oldDelegate.tile != tile;
}
