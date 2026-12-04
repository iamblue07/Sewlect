import 'dart:ui';

import 'package:sewlect_ui/src/foundations/tokens/hang_tag_spec.dart';
import 'package:sewlect_ui/src/materials/outline/surface_outline.dart';

class HangTagOutline extends SurfaceOutline {
  const new();

  static const _spec = HangTagSpec();

  @override
  Path outerPath(Rect rect) => _notched(rect);

  @override
  Path insetPath(Rect rect, double inset) => _notched(rect.deflate(inset));

  Path _notched(Rect rect) {
    final left = rect.left;
    final right = rect.right;
    final bottom = rect.bottom;
    final shoulder = rect.top + rect.height * _spec.notchDrop;
    final radius = Radius.circular(_spec.bottomRadius);
    return Path()
      ..moveTo(left + rect.width * _spec.notchStart, rect.top)
      ..lineTo(right - rect.width * _spec.notchStart, rect.top)
      ..lineTo(right, shoulder)
      ..lineTo(right, bottom - radius.y)
      ..arcToPoint(Offset(right - radius.x, bottom), radius: radius)
      ..lineTo(left + radius.x, bottom)
      ..arcToPoint(Offset(left, bottom - radius.y), radius: radius)
      ..lineTo(left, shoulder)
      ..close();
  }
}
