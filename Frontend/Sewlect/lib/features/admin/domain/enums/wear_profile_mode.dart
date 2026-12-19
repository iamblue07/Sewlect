/// Which pieces a wear profile run covers, and how.
enum WearProfileMode {
  /// Pieces that aren't profiled yet, with the judge. The default.
  newPieces('NEW'),

  /// Pieces that are profiled, with the rules only: free, no judge calls.
  rulesOnly('RULES'),

  /// Every piece again, with the judge.
  everything('ALL');

  new(this.wire);

  final String wire;

  /// The mode a wire name stands for, or null when there is none or it isn't
  /// known.
  static WearProfileMode? fromWire(String? wire) {
    for (final mode in values) {
      if (mode.wire == wire) {
        return mode;
      }
    }
    return null;
  }
}
