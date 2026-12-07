final class SkeletonSpec {
  const new();

  double get dimOpacity => 0.45;
  double get brightOpacity => 1;
  double get lineGap => 8;
  double get lastLineFactor => 0.6;

  /// The stitch inside every block, and the glint that crosses it.
  double get stitchInset => 4;
  double get stitchOpacity => 0.22;
  double get glintOpacity => 0.85;
  double get glintWidthFactor => 0.4;

  /// Blocks thinner than this have no room for a stitch.
  double get minStitchSide => 14;
}
