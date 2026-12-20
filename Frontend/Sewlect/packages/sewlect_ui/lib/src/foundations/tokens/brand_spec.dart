import 'dart:ui';

final class BrandSpec {
  const new();

  /// The mark is drawn on a square of this many units.
  double get markUnits => 64;
  double get markTileRadius => 14;

  /// The width of the tape band.
  double get markStrokeWidth => 9;

  /// Ticks stand on the outer edge of the band and reach inwards.
  double get markTickWidth => 0.95;
  double get markShortTick => 3;
  double get markLongTick => 4.8;

  /// Every this many ticks one is long.
  int get markLongEvery => 5;

  /// The wanted distance between two ticks along the band. The real spacing
  /// is adjusted so a whole number of ticks fits between the ends.
  double get markTickSpacing => 2.6;

  /// Where the first and the last tick stand, from the cut ends of the band.
  double get markTickMargin => 1.8;

  /// Below this size the short ticks drop out and only the long ones stay.
  double get markDetailSize => 32;

  /// The metal end hook: a plate across the end of the band, with a lip that
  /// folds back along one side.
  double get markHookThickness => 2.6;
  double get markHookOverhang => 1.4;
  double get markHookLip => 3.4;

  /// How far the hook swings, in radians, when the launch glint reaches it.
  double get markHookSwing => 0.12;
  double get markGlintWidth => 14;
  double get markMinSize => 20;
  double get launchMarkSize => 96;
  double get authMarkSize => 56;
  double get authWordmarkSize => 34;
  double get headerMarkSize => 28;
  double get aboutMarkSize => 40;
  double get headerWordmarkSize => 18;
  double get panelOrbSize => 56;

  /// The tape's centreline: a top bowl, slightly smaller as in type design,
  /// then a larger bottom bowl, joined with a common tangent. Both ends are
  /// cut square to the band.
  Path get markPath {
    const topCentre = Offset(32.5, 22.2);
    const topRadius = 9.4;
    const bottomRadius = 10.6;
    final bottomCentre = Offset(
      topCentre.dx,
      topCentre.dy + topRadius + bottomRadius,
    );
    const degrees = 3.141592653589793 / 180;
    return Path()
      ..arcTo(
        Rect.fromCircle(center: topCentre, radius: topRadius),
        -32 * degrees,
        -238 * degrees,
        true,
      )
      ..arcTo(
        Rect.fromCircle(center: bottomCentre, radius: bottomRadius),
        -90 * degrees,
        226 * degrees,
        false,
      );
  }
}
