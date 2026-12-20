final class AdminSpec {
  const new();

  double get auditPhotoHeight => 200;
  double get jobIconSize => 28;

  /// The catalog tape's parts, light enough for the ticks painted over them
  /// to read.
  double get tapeEmbeddedOpacity => 0.45;
  double get tapeMissingOpacity => 0.65;
  double get tapeRetiredOpacity => 0.55;

  /// A score gauge's fill when the score is above its threshold.
  double get gaugeFillOpacity => 0.35;
  double get gaugeThresholdOpacity => 0.5;
  double get gaugeThresholdWidth => 1.5;

  /// A preview count while the slider it belongs to has moved on.
  double get staleCountOpacity => 0.4;
}
