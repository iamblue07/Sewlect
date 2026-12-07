final class TapeSpec {
  const new();

  double get thickness => 24;
  double get radius => 5;
  double get fillOpacity => 0.85;
  double get borderWidth => 1;
  double get minorSpacing => 6;
  double get minorWidth => 1;
  double get minorLength => 7;
  double get minorOpacity => 0.7;
  double get majorSpacing => 30;
  double get majorWidth => 1.2;
  double get majorLength => 11;
  double get majorOpacity => 0.8;
  double get labelInset => 8;
  double get labelEdgeInset => 2;

  /// The pull-to-refresh tape: how far it takes to commit, the most it is drawn
  /// out, and how many pixels one counted numeral is.
  double get pullThreshold => 88;
  double get pullMax => 132;
  double get pullStep => 7;
}
