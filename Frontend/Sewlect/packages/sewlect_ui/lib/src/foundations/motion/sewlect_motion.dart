import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/tokens/motion_spec.dart';
import 'package:sewlect_ui/src/foundations/tokens/sewlect_duration.dart';

final class SewlectMotion {
  const new({required this.reduced});

  factory of(BuildContext context) =>
      SewlectMotion(reduced: MediaQuery.disableAnimationsOf(context));

  static const _spec = MotionSpec();

  final bool reduced;

  Duration duration(SewlectDuration duration) =>
      reduced ? Duration.zero : duration.value;

  Duration fade(SewlectDuration duration) => duration.value;

  Curve get curve => _spec.standard;

  Simulation spring({
    required double from,
    required double to,
    double velocity = 0,
  }) => reduced
      ? _SettledSimulation(to)
      : SpringSimulation(_spec.swing, from, to, velocity);
}

final class _SettledSimulation extends Simulation {
  new(this.target);

  final double target;

  @override
  double x(double time) => target;

  @override
  double dx(double time) => 0;

  @override
  bool isDone(double time) => true;
}
