import 'package:flutter/animation.dart';

final class MotionSpec {
  const new();

  Curve get standard => const Cubic(0.2, 0, 0, 1);

  SpringDescription get swing =>
      SpringDescription.withDampingRatio(mass: 1, stiffness: 220, ratio: 0.45);
}
