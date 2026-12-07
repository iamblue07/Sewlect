import 'package:flutter/foundation.dart' show clampDouble;
import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/motion/sewlect_motion.dart';
import 'package:sewlect_ui/src/foundations/motion/sewlect_spring.dart';

typedef RailStops = List<double> Function();

class RailSnapPhysics extends ScrollPhysics {
  const new({required this.stops, super.parent});

  final RailStops stops;

  @override
  RailSnapPhysics applyTo(ScrollPhysics? ancestor) =>
      RailSnapPhysics(stops: stops, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    final natural = super.createBallisticSimulation(position, velocity);
    final candidates = stops();
    if (position.outOfRange || candidates.isEmpty) {
      return natural;
    }
    final tolerance = toleranceFor(position);
    final target = nearestStop(
      candidates,
      natural?.x(double.infinity) ?? position.pixels,
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if ((target - position.pixels).abs() < tolerance.distance) {
      return null;
    }
    return ScrollSpringSimulation(
      SewlectMotion.descriptionOf(SewlectSpring.standard),
      position.pixels,
      target,
      velocity,
      tolerance: tolerance,
    );
  }
}

double nearestStop(
  List<double> stops,
  double offset,
  double minExtent,
  double maxExtent,
) {
  var best = clampDouble(offset, minExtent, maxExtent);
  var distance = double.infinity;
  for (final stop in [...stops, minExtent, maxExtent]) {
    final clamped = clampDouble(stop, minExtent, maxExtent);
    final gap = (clamped - offset).abs();
    if (gap < distance) {
      distance = gap;
      best = clamped;
    }
  }
  return best;
}
