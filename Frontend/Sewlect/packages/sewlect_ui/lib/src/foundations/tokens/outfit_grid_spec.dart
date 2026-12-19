final class OutfitGridSpec {
  const new();

  double get gap => 6;
  double get tagSlotWidth => 124;
  double get lowRowHeight => 122;
  double get heroRowHeight => 250;
  double get heroColumnRatio => 1.35;
  double get stackSplit => 0.65;
  double get ladderBlockHeight => heroRowHeight + lowRowHeight;
  double get threadSway => 18;
  double get threadSlack => 0.45;
  double get pinCenterOffsetX => 24;

  /// How much of the tag's swing the thread takes: the thread swings from the
  /// pin by this share of the tag's angle, so the tag's eyelet follows it.
  double get threadSwingShare => 0.7;
}
