import 'dart:ui';

import 'package:sewlect_ui/src/foundations/tokens/hang_tag_spec.dart';
import 'package:sewlect_ui/src/materials/outline/surface_outline.dart';

class HorizontalHangTagOutline extends SurfaceOutline {
  const new({this.notchDepth, this.cornerRadius});

  final double? notchDepth;
  final double? cornerRadius;

  static const _spec = HangTagSpec();

  @override
  Path outerPath(Rect rect) => _notched(rect);

  @override
  Path insetPath(Rect rect, double inset) => _notched(rect.deflate(inset));

  Path _notched(Rect rect) {
    final notch = notchDepth ?? _spec.horizontalNotchDepth;
    final radius = Radius.circular(cornerRadius ?? _spec.horizontalRadius);
    final middle = rect.center.dy;
    return Path()
      ..moveTo(rect.left + notch, rect.top)
      ..lineTo(rect.right - radius.x, rect.top)
      ..arcToPoint(Offset(rect.right, rect.top + radius.y), radius: radius)
      ..lineTo(rect.right, rect.bottom - radius.y)
      ..arcToPoint(Offset(rect.right - radius.x, rect.bottom), radius: radius)
      ..lineTo(rect.left + notch, rect.bottom)
      ..lineTo(rect.left, middle)
      ..close();
  }
}
