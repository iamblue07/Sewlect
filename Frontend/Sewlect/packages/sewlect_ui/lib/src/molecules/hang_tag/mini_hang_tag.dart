import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/atoms/price/sewlect_price.dart';
import 'package:sewlect_ui/src/atoms/price/sewlect_price_size.dart';
import 'package:sewlect_ui/src/atoms/price/sewlect_price_tone.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/surface/outline_shadow_painter.dart';
import 'package:sewlect_ui/src/materials/surface/outline_surface_painter.dart';
import 'package:sewlect_ui/src/molecules/hang_tag/horizontal_hang_tag_outline.dart';

class MiniHangTag extends StatelessWidget {
  const new({required this.price, super.key});

  final num price;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.savedTile;
    final outline = HorizontalHangTagOutline(
      notchDepth: spec.tagNotchDepth,
      cornerRadius: spec.tagRadius,
    );

    return Transform.rotate(
      angle: spec.tagRotationDegrees * math.pi / 180,
      child: CustomPaint(
        painter: OutlineShadowPainter(
          outline: outline,
          shadows: [theme.shadows.acrylic],
        ),
        child: CustomPaint(
          painter: OutlineSurfacePainter(
            outline: outline,
            gradient: theme.gradients.acrylic,
            insetShadows: [theme.hangTag.highlight],
          ),
          foregroundPainter: _EyeletPainter(
            start: spec.tagEyeletStart,
            diameter: spec.tagEyeletDiameter,
            color: theme.colors.canvas,
          ),
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              spec.tagStartPadding,
              spec.tagVerticalPadding,
              spec.tagEndPadding,
              spec.tagVerticalPadding,
            ),
            child: SewlectPrice(
              price,
              size: SewlectPriceSize.small,
              tone: SewlectPriceTone.onGradient,
            ),
          ),
        ),
      ),
    );
  }
}

class _EyeletPainter extends CustomPainter {
  const new({required this.start, required this.diameter, required this.color});

  final double start;
  final double diameter;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(
      Offset(start + diameter / 2, size.height / 2),
      diameter / 2,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_EyeletPainter oldDelegate) =>
      oldDelegate.start != start ||
      oldDelegate.diameter != diameter ||
      oldDelegate.color != color;
}
