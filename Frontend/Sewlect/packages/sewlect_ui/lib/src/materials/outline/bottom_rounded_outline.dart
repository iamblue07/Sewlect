import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:sewlect_ui/src/materials/outline/surface_outline.dart';

@immutable
class BottomRoundedOutline extends SurfaceOutline {
  const new(this.radius);

  final double radius;

  @override
  Path outerPath(Rect rect) => _edges(rect, 0)..close();

  @override
  Path insetPath(Rect rect, double inset) => _edges(rect, inset);

  Path _edges(Rect rect, double inset) {
    final left = rect.left + inset;
    final right = rect.right - inset;
    final bottom = rect.bottom - inset;
    final corner = Radius.circular(
      math.max(0, math.min(radius - inset, rect.shortestSide / 2)),
    );
    return Path()
      ..moveTo(left, rect.top)
      ..lineTo(left, bottom - corner.y)
      ..arcToPoint(
        Offset(left + corner.x, bottom),
        radius: corner,
        clockwise: false,
      )
      ..lineTo(right - corner.x, bottom)
      ..arcToPoint(
        Offset(right, bottom - corner.y),
        radius: corner,
        clockwise: false,
      )
      ..lineTo(right, rect.top);
  }

  @override
  bool operator ==(Object other) =>
      other is BottomRoundedOutline && other.radius == radius;

  @override
  int get hashCode => radius.hashCode;
}
