final class NavBarSpec {
  const new();

  double get height => 64;
  double get sideMargin => 14;
  double get bottomGap => 12;
  double get itemWidth => 70;
  double get iconSize => 22;
  double get labelGap => 2;
  double get orbSize => 30;
  double get orbIconSize => 18;
  double get stitchOpacity => 0.25;

  /// The stitch sewn under the active tab's icon.
  double get stitchWidth => 18;
  double get footprint => height + bottomGap;
}
