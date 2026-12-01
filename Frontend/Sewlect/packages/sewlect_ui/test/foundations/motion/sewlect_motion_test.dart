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
}
