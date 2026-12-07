import 'dart:math' as math;

import 'package:flutter/animation.dart';

final class MotionSpec {
  const new();

  Curve get standard => const Cubic(0.2, 0, 0, 1);

  SpringDescription get gentle =>
      SpringDescription.withDampingRatio(mass: 1, stiffness: 120, ratio: 0.9);

  SpringDescription get standardSpring =>
      SpringDescription.withDampingRatio(mass: 1, stiffness: 260, ratio: 0.8);

  SpringDescription get snappy =>
      SpringDescription.withDampingRatio(mass: 1, stiffness: 520, ratio: 0.75);

  double get pendulumStiffness => 40;
  double get pendulumDampingRatio => 0.15;

  SpringDescription get pendulum => SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: pendulumStiffness,
    ratio: pendulumDampingRatio,
  );

  double get tagFirstViewPeak => 5;
  double get tagLikePeak => 3;
  double get tagSwayGain => 0.0012;
  double get tagSwayCap => 3;
  double get tagSwayMinSpeed => 400;

  double pendulumVelocityForPeak(double peak) {
    final natural = math.sqrt(pendulumStiffness);
    final damped =
        natural * math.sqrt(1 - pendulumDampingRatio * pendulumDampingRatio);
    final decay = pendulumDampingRatio * natural;
    final peakTime = math.atan(damped / decay) / damped;
    final peakPerVelocity =
        math.exp(-decay * peakTime) * math.sin(damped * peakTime) / damped;
    return peak / peakPerVelocity;
  }
}
