import 'dart:math' as math;
import 'dart:ui';

import 'package:sewlect_ui/src/materials/outline/surface_outline.dart';

class RoundedRectOutline extends SurfaceOutline {
  const new(this.radius);

  final double radius;

  @override
  Path outerPath(Rect rect) => Path()..addRRect(_rrect(rect, 0));

  @override
  Path insetPath(Rect rect, double inset) =>
      Path()..addRRect(_rrect(rect, inset));

  RRect _rrect(Rect rect, double inset) {
    final outer = math.min(radius, rect.shortestSide / 2);
    final inner = rect.deflate(inset);
    final resolved = math
        .max(0, math.min(outer - inset, inner.shortestSide / 2))
        .toDouble();
    return RRect.fromRectAndRadius(inner, Radius.circular(resolved));
  }
}
