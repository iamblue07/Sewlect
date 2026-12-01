final class UnreadablePhotoException implements Exception {
  const new(this.cause);

  final Object cause;

  @override
  String toString() => 'UnreadablePhotoException: $cause';
}
