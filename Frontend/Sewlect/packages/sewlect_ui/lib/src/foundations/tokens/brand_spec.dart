import 'dart:ui';

final class BrandSpec {
  const new();

  double get markUnits => 64;
  double get markTileRadius => 14;
  double get markStrokeWidth => 10;
  double get markTickWidth => 4;
  double get markTickDash => 1.2;
  double get markTickGap => 3.2;
  Offset get markDotCenter => const Offset(19.8, 44);
  double get markDotRadius => 3.2;
  double get markMinSize => 20;
  double get launchMarkSize => 96;
  double get authMarkSize => 56;
  double get authWordmarkSize => 34;
  double get headerMarkSize => 28;
  double get headerWordmarkSize => 18;
  double get panelOrbSize => 56;

  Path get markPath => Path()
    ..moveTo(43, 17.5)
    ..relativeCubicTo(-3, -3.8, -7.2, -5.2, -11.4, -5.2)
    ..relativeCubicTo(-6.2, 0, -10.6, 3.6, -10.6, 8.6)
    ..relativeCubicTo(0, 11.4, 22.6, 7, 22.6, 19.4)
    ..relativeCubicTo(0, 5.8, -5, 9.6, -11.8, 9.6)
    ..relativeCubicTo(-5.2, 0, -9.6, -2, -12, -6);
}
