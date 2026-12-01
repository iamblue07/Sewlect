import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:sewlect_ui/src/materials/outline/surface_outline.dart';
import 'package:sewlect_ui/src/materials/surface/shadow_paint.dart';

class OutlineSurfacePainter extends CustomPainter {
  const new({
    required this.outline,
    this.color,
    this.gradient,
    this.borderColor,
    this.borderWidth = 0,
    this.insetShadows = const [],
  });

  final SurfaceOutline outline;
  final Color? color;
  final Gradient? gradient;
  final Color? borderColor;
  final double borderWidth;
  final List<BoxShadow> insetShadows;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final body = outline.outerPath(rect);
    final fill = Paint();
    if (gradient case final gradient?) {
      fill.shader = gradient.createShader(rect);
    } else if (color case final color?) {
      fill.color = color;
    }
    canvas.drawPath(body, fill);

    if (insetShadows.isNotEmpty) {
      canvas
        ..save()
        ..clipPath(body);
      for (final shadow in insetShadows) {
        final reach = shadow.blurRadius * 2 + shadow.offset.distance;
        canvas.drawPath(
          outsideOf(body.shift(shadow.offset), rect.inflate(reach)),
          shadowPaint(shadow),
        );
      }
      canvas.restore();
    }

    if (borderColor case final borderColor? when borderWidth > 0) {
      canvas.drawPath(
        outline.insetPath(rect, borderWidth / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = borderWidth
          ..color = borderColor,
      );
    }
  }

  @override
  bool shouldRepaint(OutlineSurfacePainter oldDelegate) =>
      oldDelegate.outline != outline ||
      oldDelegate.color != color ||
      oldDelegate.gradient != gradient ||
      oldDelegate.borderColor != borderColor ||
      oldDelegate.borderWidth != borderWidth ||
      !listEquals(oldDelegate.insetShadows, insetShadows);
}
