enum JobParameter {
  limit('limit'),
  model('model'),
  thresholds('thresholds'),
  reaudit('reaudit'),
  minConfidence('minConfidence'),
  maxScore('maxScore'),
  dryRun('dryRun'),
  reprofile('reprofile');

  new(this.wire);

  final String wire;

  static JobParameter? fromWire(String wire) {
    for (final parameter in values) {
      if (parameter.wire == wire) {
        return parameter;
      }
    }
    return null;
  }
}
