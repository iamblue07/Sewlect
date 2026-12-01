import 'dart:math' as math;
import 'dart:ui';

Path dashedPath(
  Path source, {
  required double dash,
  required double gap,
  double progress = 1,
  double phase = 0,
}) {
  final period = dash + gap;
  final offset = period > 0 ? phase % period : 0.0;
  final metrics = source.computeMetrics().toList();
  final total = metrics.fold<double>(0, (sum, metric) => sum + metric.length);
  var remaining = total * progress.clamp(0, 1);
  final result = Path();
  for (final metric in metrics) {
    if (remaining <= 0) {
      break;
    }
    final limit = math.min(metric.length, remaining);
    for (var start = offset - period; start < limit; start += period) {
      final from = math.max(start, 0).toDouble();
      final to = math.min(start + dash, limit);
      if (to > from) {
        result.addPath(metric.extractPath(from, to), Offset.zero);
      }
    }
    remaining -= metric.length;
  }
  return result;
}
