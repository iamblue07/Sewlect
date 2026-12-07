import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:sewlect_ui/src/foundations/tokens/brand_spec.dart';

final Expando<TapeMarkGeometry> _geometries = Expando<TapeMarkGeometry>();

/// The geometry for [spec], worked out once.
TapeMarkGeometry tapeMarkGeometryOf(BrandSpec spec) =>
    _geometries[spec] ??= TapeMarkGeometry(spec);

/// One tick on the tape: it stands on the band's outer edge and reaches in.
final class MarkTick {
  const new({required this.from, required this.to, required this.long});

  final Offset from;
  final Offset to;
  final bool long;
}

/// The geometry of the tape S, worked out once from [BrandSpec].
///
/// Ticks are placed by arc length along the band, on the outer edge of each
/// bowl, perpendicular to the band. The spacing is adjusted so a whole number
/// of ticks, groups of [BrandSpec.markLongEvery], fits between the two ends.
final class TapeMarkGeometry {
  new(this.spec) {
    centreline = spec.markPath;
    _metric = centreline.computeMetrics().first;
    length = _metric.length;
    ticks = _placeTicks();
    _tail = _metric.getTangentForOffset(length)!;
  }

  final BrandSpec spec;
  late final Path centreline;
  late final PathMetric _metric;
  late final Tangent _tail;

  /// The arc length of the centreline.
  late final double length;
  late final List<MarkTick> ticks;

  /// The point on the centreline at [fraction] of the way from the head (0) to
  /// the tail (1).
  Offset pointAt(double fraction) =>
      _metric.getTangentForOffset(length * fraction.clamp(0, 1))!.position;

  /// The part of the centreline between two fractions.
  Path slice(double from, double to) =>
      _metric.extractPath(length * from.clamp(0, 1), length * to.clamp(0, 1));

  /// The metal end hook at the tail, turned by [swing] radians about the
  /// band's end.
  Path hook({double swing = 0}) {
    final width = spec.markStrokeWidth;
    final half = width / 2 + spec.markHookOverhang;
    final thick = spec.markHookThickness;
    final lip = spec.markHookLip;
    final local = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(0, -half, thick, half),
          Radius.circular(thick / 2.6),
        ),
      )
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(-lip, -half, thick * 0.6, -half + thick * 0.8),
          Radius.circular(thick / 3),
        ),
      );
    final angle = math.atan2(_tail.vector.dy, _tail.vector.dx) + swing;
    final cos = math.cos(angle);
    final sin = math.sin(angle);
    final at = _tail.position;
    final matrix = Float64List.fromList([
      cos, sin, 0, 0, //
      -sin, cos, 0, 0, //
      0, 0, 1, 0, //
      at.dx, at.dy, 0, 1,
    ]);
    return local.transform(matrix);
  }

  List<MarkTick> _placeTicks() {
    final margin = spec.markTickMargin;
    final span = length - 2 * margin;
    final groups = math.max(
      1,
      (span / spec.markTickSpacing / spec.markLongEvery).round(),
    );
    final intervals = groups * spec.markLongEvery;
    final step = span / intervals;
    final reach = spec.markStrokeWidth / 2;
    final result = <MarkTick>[];
    var side = 1.0;
    for (var index = 0; index <= intervals; index++) {
      final at = margin + index * step;
      final tangent = _metric.getTangentForOffset(at)!;
      final ahead = _metric
          .getTangentForOffset(math.min(length, at + 0.5))!
          .vector;
      final behind = _metric.getTangentForOffset(math.max(0, at - 0.5))!.vector;
      // The tangent turns towards the centre of the bend, so the outer edge
      // is on the other side.
      final turn = ahead - behind;
      var normal = Offset(-tangent.vector.dy, tangent.vector.dx);
      final bend = normal.dx * turn.dx + normal.dy * turn.dy;
      if (bend.abs() > 0.02) {
        side = bend < 0 ? 1 : -1;
      }
      normal *= side;
      final long = index % spec.markLongEvery == 0;
      final edge = tangent.position + normal * reach;
      final inward = long ? spec.markLongTick : spec.markShortTick;
      result.add(MarkTick(from: edge, to: edge - normal * inward, long: long));
    }
    return result;
  }
}
