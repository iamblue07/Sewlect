/// A time left as "h:mm:ss", such as "0:00:59" or "12:05:03".
String formatCountdown(Duration left) {
  String two(int value) => value.toString().padLeft(2, '0');
  return '${left.inHours}:${two(left.inMinutes % 60)}'
      ':${two(left.inSeconds % 60)}';
}
