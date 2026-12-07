/// Why the server can't run a job type right now.
enum JobUnavailableReason {
  providerNotConfigured('PROVIDER_NOT_CONFIGURED'),
  unknown('');

  new(this.wire);

  final String wire;

  static JobUnavailableReason fromWire(String wire) => values.firstWhere(
    (reason) => reason.wire == wire && reason != unknown,
    orElse: () => unknown,
  );
}
