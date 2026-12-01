enum MeasurementKind {
  height(max: 300),
  weight(max: 500),
  footLength(max: 50);

  new({required this.max});

  final double max;
}
