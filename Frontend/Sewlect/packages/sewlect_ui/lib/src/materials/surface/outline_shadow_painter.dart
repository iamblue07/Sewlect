import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:sewlect_ui/src/materials/outline/surface_outline.dart';
import 'package:sewlect_ui/src/materials/surface/shadow_paint.dart';

class OutlineShadowPainter extends CustomPainter {
  const new({required this.outline, required this.shadows});

  final SurfaceOutline outline;
  final List<BoxShadow> shadows;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final body = outline.outerPath(rect);
    for (final shadow in shadows) {
      final reach =
          shadow.blurRadius * 2 +
          shadow.spreadRadius.abs() +
          shadow.offset.distance;
      canvas
        ..save()
        ..clipPath(outsideOf(body, rect.inflate(reach)))
        ..drawPath(
          outline.insetPath(rect, -shadow.spreadRadius).shift(shadow.offset),
          shadowPaint(shadow),
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(OutlineShadowPainter oldDelegate) =>
      oldDelegate.outline != outline ||
      !listEquals(oldDelegate.shadows, shadows);
}
