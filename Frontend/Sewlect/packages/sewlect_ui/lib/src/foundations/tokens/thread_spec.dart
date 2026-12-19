import 'dart:ui';

final class ThreadSpec {
  const new();

  double get tagWidth => 1.6;
  double get tagDashWidth => 0.7;
  double get tagDash => 2;
  double get tagGap => 3;
  double get tagDashOpacity => 0.9;
  double get spineWidth => 1.6;
  double get spineOpacity => 0.45;
  Offset get tagFromControl => const Offset(-30, -46);
  Offset get tagToControl => const Offset(26, 54);

  /// The beads a hanging thread is simulated with.
  int get ropeBeads => 12;

  /// How fast a ripple runs along the thread, in beads per second. Lower is a
  /// softer thread that bows more behind its tag; higher is a stiffer one.
  double get ropeWaveSpeed => 40;

  /// How quickly the thread's own motion dies away, per second.
  double get ropeDamping => 3.5;
}
