import 'dart:ui';

abstract class SurfaceOutline {
  const new();

  Path outerPath(Rect rect);

  Path insetPath(Rect rect, double inset);
}
