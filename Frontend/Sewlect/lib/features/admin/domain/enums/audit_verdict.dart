enum AuditVerdict {
  retire('RETIRE'),
  fix('FIX'),
  review('REVIEW'),
  ok('OK'),
  unknown('');

  new(this.wire);

  final String wire;

  /// Retire cards need the button; they cannot be swiped.
  bool get swipeable => this != retire;

  static AuditVerdict fromWire(String wire) => values.firstWhere(
    (verdict) => verdict.wire == wire && verdict != unknown,
    orElse: () => unknown,
  );
}
