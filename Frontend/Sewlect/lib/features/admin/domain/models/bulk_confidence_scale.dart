/// The "Minimum confidence" slider of the bulk apply: 0% to 100% in steps of
/// 1%, so the index is the percent. Both sheets that show it read this.
abstract final class BulkConfidenceScale {
  static const stops = 101;
  static const defaultIndex = 90;

  /// Below this, the sheets warn that the suggestions are often wrong.
  static const warnBelow = 70;

  static const startPercent = 0;
  static const int endPercent = stops - 1;

  /// What the job is sent: 0 is `0.0` and 100 is `1.0`.
  static double minConfidenceAt(int index) => index / 100;

  static bool warnsAt(int index) => index < warnBelow;
}
