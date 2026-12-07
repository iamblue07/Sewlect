import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/motion/sewlect_spring.dart';
import 'package:sewlect_ui/src/foundations/tokens/motion_spec.dart';
import 'package:sewlect_ui/src/foundations/tokens/sewlect_duration.dart';

final class SewlectMotion {
  const new({required this.reduced});

  factory of(BuildContext context) =>
      SewlectMotion(reduced: MediaQuery.disableAnimationsOf(context));

  static const _spec = MotionSpec();

  final bool reduced;

  /// The spring of a preset, for physics that have no [BuildContext].
  static SpringDescription descriptionOf(SewlectSpring preset) =>
      switch (preset) {
        SewlectSpring.gentle => _spec.gentle,
        SewlectSpring.standard => _spec.standardSpring,
        SewlectSpring.snappy => _spec.snappy,
      };

  Duration duration(SewlectDuration duration) =>
      reduced ? Duration.zero : duration.value;

  Duration fade(SewlectDuration duration) => duration.value;

  Curve get curve => _spec.standard;

  Simulation spring({
    required double from,
    required double to,
    double velocity = 0,
    SewlectSpring preset = SewlectSpring.standard,
  }) => reduced
      ? _SettledSimulation(to)
      : SpringSimulation(descriptionOf(preset), from, to, velocity);

  Simulation pendulum({
    required double rest,
    required double from,
    double velocity = 0,
  }) => reduced
      ? _SettledSimulation(rest)
      : SpringSimulation(_spec.pendulum, from, rest, velocity);

  double pendulumVelocityForPeak(double peak) =>
      _spec.pendulumVelocityForPeak(peak);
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
