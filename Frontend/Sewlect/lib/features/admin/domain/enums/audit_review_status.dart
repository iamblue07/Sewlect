enum AuditReviewStatus {
  open('OPEN'),
  applied('APPLIED'),
  retired('RETIRED'),
  dismissed('DISMISSED'),
  superseded('SUPERSEDED'),
  unknown('');

  new(this.wire);

  final String wire;

  static AuditReviewStatus fromWire(String wire) => values.firstWhere(
    (status) => status.wire == wire && status != unknown,
    orElse: () => unknown,
  );
}
