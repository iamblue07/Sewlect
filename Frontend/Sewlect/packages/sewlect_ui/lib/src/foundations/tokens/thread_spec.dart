import 'dart:ui';

final class ThreadSpec {
  const new();

  double get tagWidth => 1.6;
  double get tagDashWidth => 0.7;
  double get tagDash => 2;
  double get tagGap => 3;
  double get tagDashOpacity => 0.9;
  double get spineWidth => 1.6;
  double get spineOpacity => 0.45;
  Offset get tagFromControl => const Offset(-30, -46);
  Offset get tagToControl => const Offset(26, 54);
}
