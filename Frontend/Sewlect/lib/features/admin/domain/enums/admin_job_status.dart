enum AdminJobStatus {
  queued('QUEUED'),
  running('RUNNING'),
  cancelling('CANCELLING'),
  succeeded('SUCCEEDED'),
  failed('FAILED'),
  cancelled('CANCELLED'),
  interrupted('INTERRUPTED'),
  unknown('');

  new(this.wire);

  final String wire;

  /// Still doing work, or about to.
  bool get active => switch (this) {
    queued || running || cancelling => true,
    _ => false,
  };

  /// Nothing more will happen unless somebody resumes it.
  bool get settled => !active;

  bool get canCancel => switch (this) {
    queued || running || interrupted => true,
    _ => false,
  };

  bool get canResume => this == interrupted || this == failed;

  static AdminJobStatus fromWire(String wire) => values.firstWhere(
    (status) => status.wire == wire && status != unknown,
    orElse: () => unknown,
  );
}
