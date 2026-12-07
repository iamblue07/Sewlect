final class EmptyStateSpec {
  const new();

  double get iconSize => 40;

  /// The paper swatch the empty and error states sit on: its size, the glyph
  /// on it, and the small tilt it is pinned at (in radians).
  double get swatchWidth => 96;
  double get swatchHeight => 72;
  double get swatchGlyphSize => 30;
  double get swatchTilt => -0.05;
  double get swatchInset => 5;
}
