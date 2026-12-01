import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect_ui/src/materials/stitch/dashed_path.dart';

void main() {
  final line = Path()
    ..moveTo(0, 0)
    ..lineTo(20, 0);

  List<(double, double)> segments(Path path) => [
    for (final metric in path.computeMetrics())
      (
        metric.getTangentForOffset(0)!.position.dx,
        metric.getTangentForOffset(metric.length)!.position.dx,
      ),
  ];

  test('phase 0 starts the pattern at the start of the path', () {
    expect(segments(dashedPath(line, dash: 4, gap: 3)), [
      (0, 4),
      (7, 11),
      (14, 18),
    ]);
  });

  test('phase 0 equals the output without a phase', () {
    final withoutPhase = segments(dashedPath(line, dash: 4, gap: 3));
    final withPhase = segments(dashedPath(line, dash: 4, gap: 3, phase: 0));
    expect(withPhase, withoutPhase);
  });

  test('a phase starts the pattern that far along the path', () {
    expect(segments(dashedPath(line, dash: 4, gap: 3, phase: 2)), [
      (2, 6),
      (9, 13),
      (16, 20),
    ]);
  });

  test('the dash before the phase point shows its tail', () {
    expect(segments(dashedPath(line, dash: 4, gap: 3, phase: 5)), [
      (0, 2),
      (5, 9),
      (12, 16),
      (19, 20),
    ]);
  });

  test('a full period of phase gives the original pattern', () {
    expect(
      segments(dashedPath(line, dash: 4, gap: 3, phase: 7)),
      segments(dashedPath(line, dash: 4, gap: 3)),
    );
  });

  test('progress still limits a phased pattern', () {
    expect(
      segments(dashedPath(line, dash: 4, gap: 3, phase: 2, progress: 0.5)),
      [(2, 6), (9, 10)],
    );
  });
}
