import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:sewlect_ui/src/materials/outline/surface_outline.dart';

@immutable
class BubbleOutline extends SurfaceOutline {
  const new({
    required this.radius,
    required this.tailRadius,
    required this.tailAtEnd,
  });

  final double radius;
  final double tailRadius;
  final bool tailAtEnd;

  @override
  Path outerPath(Rect rect) => Path()..addRRect(_rrect(rect, 0));

  @override
  Path insetPath(Rect rect, double inset) =>
      Path()..addRRect(_rrect(rect, inset));

  RRect _rrect(Rect rect, double inset) {
    final inner = rect.deflate(inset);
    Radius corner(double outer) => Radius.circular(
      math.max(0, math.min(outer - inset, inner.shortestSide / 2)).toDouble(),
    );
    return RRect.fromRectAndCorners(
      inner,
      topLeft: corner(tailAtEnd ? radius : tailRadius),
      topRight: corner(radius),
      bottomLeft: corner(radius),
      bottomRight: corner(tailAtEnd ? tailRadius : radius),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BubbleOutline &&
      other.radius == radius &&
      other.tailRadius == tailRadius &&
      other.tailAtEnd == tailAtEnd;

  @override
  int get hashCode => Object.hash(radius, tailRadius, tailAtEnd);
}
