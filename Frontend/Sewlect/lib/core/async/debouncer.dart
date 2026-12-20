import 'dart:async';

/// Runs only the last of a burst of actions, once [delay] passed without a
/// new one.
final class Debouncer {
  new(this.delay);

  final Duration delay;
  Timer? _timer;
  bool _disposed = false;

  void run(void Function() action) {
    _timer?.cancel();
    if (!_disposed) {
      _timer = Timer(delay, action);
    }
  }

  /// Drops the action waiting to run, if any.
  void cancel() {
    _timer?.cancel();
    _timer = null;
  }

  /// Drops the action waiting to run, and every later one.
  void dispose() {
    _disposed = true;
    cancel();
  }
}
