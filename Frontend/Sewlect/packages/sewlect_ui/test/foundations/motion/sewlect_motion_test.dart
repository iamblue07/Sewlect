import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

void main() {
  Future<SewlectMotion> resolve(
    WidgetTester tester, {
    required bool disableAnimations,
  }) async {
    late SewlectMotion motion;
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(disableAnimations: disableAnimations),
        child: Builder(
          builder: (context) {
            motion = context.sewlectMotion;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    return motion;
  }

  testWidgets('durations resolve to their tokens', (tester) async {
    final motion = await resolve(tester, disableAnimations: false);
    expect(
      motion.duration(SewlectDuration.short),
      const Duration(milliseconds: 150),
    );
    expect(
      motion.duration(SewlectDuration.medium),
      const Duration(milliseconds: 250),
    );
    expect(
      motion.duration(SewlectDuration.long),
      const Duration(milliseconds: 400),
    );
  });

  testWidgets('reduced motion resolves every duration to zero', (tester) async {
    final motion = await resolve(tester, disableAnimations: true);
    for (final duration in SewlectDuration.values) {
      expect(motion.duration(duration), Duration.zero);
    }
  });

  testWidgets('reduced motion settles springs at their end state', (
    tester,
  ) async {
    final motion = await resolve(tester, disableAnimations: true);
    final spring = motion.spring(from: -4, to: 0, velocity: 3);
    expect(spring.isDone(0), isTrue);
    expect(spring.x(0), 0);
    expect(spring.dx(0), 0);
  });

  testWidgets('springs move when motion is allowed', (tester) async {
    final motion = await resolve(tester, disableAnimations: false);
    final spring = motion.spring(from: -4, to: 0);
    expect(spring.isDone(0), isFalse);
    expect(spring.x(0), -4);
  });

  testWidgets('every preset settles on its target', (tester) async {
    final motion = await resolve(tester, disableAnimations: false);
    for (final preset in SewlectSpring.values) {
      final spring = motion.spring(from: 0, to: 10, preset: preset);
      expect(spring.x(0), 0);
      expect(spring.x(5), closeTo(10, 0.01));
      expect(spring.isDone(5), isTrue);
    }
  });

  testWidgets('the presets get stiffer from gentle to snappy', (tester) async {
    final motion = await resolve(tester, disableAnimations: false);
    double at(SewlectSpring preset) =>
        motion.spring(from: 0, to: 10, preset: preset).x(0.1);

    expect(at(SewlectSpring.gentle), lessThan(at(SewlectSpring.standard)));
    expect(at(SewlectSpring.standard), lessThan(at(SewlectSpring.snappy)));
  });

  testWidgets('the pendulum starts at rest and peaks where it was asked', (
    tester,
  ) async {
    final motion = await resolve(tester, disableAnimations: false);
    final pendulum = motion.pendulum(
      rest: 0,
      from: 0,
      velocity: motion.pendulumVelocityForPeak(5),
    );

    var peak = 0.0;
    for (var millis = 0; millis <= 2000; millis += 5) {
      peak = peak < pendulum.x(millis / 1000).abs()
          ? pendulum.x(millis / 1000).abs()
          : peak;
    }

    expect(pendulum.x(0), 0);
    expect(pendulum.isDone(0), isFalse);
    expect(peak, closeTo(5, 0.05));
  });

  testWidgets('reduced motion settles the pendulum at rest', (tester) async {
    final motion = await resolve(tester, disableAnimations: true);
    final pendulum = motion.pendulum(rest: 1, from: 3, velocity: 40);

    expect(pendulum.isDone(0), isTrue);
    expect(pendulum.x(0), 1);
  });
}
