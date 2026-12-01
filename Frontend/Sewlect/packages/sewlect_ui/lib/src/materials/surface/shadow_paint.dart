import 'package:flutter/painting.dart';

Paint shadowPaint(BoxShadow shadow) {
  final paint = Paint()..color = shadow.color;
  if (shadow.blurRadius > 0) {
    paint.maskFilter = MaskFilter.blur(BlurStyle.normal, shadow.blurSigma);
  }
  return paint;
}

Path outsideOf(Path shape, Rect bounds) =>
    Path.combine(PathOperation.difference, Path()..addRect(bounds), shape);
