class AppEnvironmentException implements Exception {
  const new({required this.key, required this.problem});

  final String key;
  final String problem;

  @override
  String toString() =>
      'AppEnvironmentException: $key $problem. '
      'Run with --dart-define-from-file=env/dev.json.';
}
