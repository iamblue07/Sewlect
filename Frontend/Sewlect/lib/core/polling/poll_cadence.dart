final class PollCadence {
  const new({
    required this.initialInterval,
    required this.backOffAfter,
    required this.laterInterval,
    required this.hardCap,
  });

  static const tryOn = PollCadence(
    initialInterval: Duration(seconds: 3),
    backOffAfter: Duration(minutes: 2),
    laterInterval: Duration(seconds: 10),
    hardCap: Duration(minutes: 16),
  );

  static const stylistResults = PollCadence(
    initialInterval: Duration(seconds: 2),
    backOffAfter: Duration(seconds: 30),
    laterInterval: Duration(seconds: 5),
    hardCap: Duration(minutes: 11),
  );

  final Duration initialInterval;
  final Duration backOffAfter;
  final Duration laterInterval;
  final Duration hardCap;

  Duration intervalAt(Duration elapsed) =>
      elapsed < backOffAfter ? initialInterval : laterInterval;
}
