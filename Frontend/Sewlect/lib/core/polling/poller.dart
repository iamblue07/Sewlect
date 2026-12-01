import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/polling/poll_cadence.dart';

final class Poller {
  const new({required this._foreground});

  final ValueListenable<bool> _foreground;

  Stream<T> poll<T>({
    required Future<T> Function() fetch,
    required bool Function(T result) isTerminal,
    required PollCadence cadence,
  }) {
    late final _PollRun<T> run;
    final controller = StreamController<T>(
      onListen: () => run.start(),
      onCancel: () => run.stop(),
    );
    run = _PollRun(
      controller: controller,
      fetch: fetch,
      isTerminal: isTerminal,
      cadence: cadence,
      foreground: _foreground,
    );
    return controller.stream;
  }
}

final class _PollRun<T> {
  new({
    required this._controller,
    required this._fetch,
    required this._isTerminal,
    required this._cadence,
    required this._foreground,
  });

  final StreamController<T> _controller;
  final Future<T> Function() _fetch;
  final bool Function(T result) _isTerminal;
  final PollCadence _cadence;
  final ValueListenable<bool> _foreground;

  late final DateTime _startedAt;
  Timer? _timer;
  bool _due = false;
  bool _stopped = false;

  Duration get _elapsed => clock.now().difference(_startedAt);

  void start() {
    _startedAt = clock.now();
    _foreground.addListener(_onForegroundChanged);
    _pollWhenForeground();
  }

  void stop() {
    if (_stopped) {
      return;
    }
    _stopped = true;
    _timer?.cancel();
    _foreground.removeListener(_onForegroundChanged);
  }

  void _pollWhenForeground() {
    if (_foreground.value) {
      unawaited(_poll());
    } else {
      _due = true;
    }
  }

  void _onForegroundChanged() {
    if (_stopped) {
      return;
    }
    if (_foreground.value) {
      if (_due) {
        _due = false;
        unawaited(_poll());
      }
    } else if (_timer?.isActive ?? false) {
      _timer?.cancel();
      _due = true;
    }
  }

  Future<void> _poll() async {
    if (_stopped) {
      return;
    }
    if (_elapsed >= _cadence.hardCap) {
      _close(const AppFailure.timedOut());
      return;
    }
    try {
      final result = await _fetch();
      if (_stopped) {
        return;
      }
      _controller.add(result);
      if (_isTerminal(result)) {
        _close();
        return;
      }
    } on Object catch (error, stackTrace) {
      if (_stopped) {
        return;
      }
      if (!_isTransient(error)) {
        _close(error, stackTrace);
        return;
      }
    }
    _scheduleNext();
  }

  void _scheduleNext() {
    if (!_foreground.value) {
      _due = true;
      return;
    }
    _timer = Timer(_cadence.intervalAt(_elapsed), _pollWhenForeground);
  }

  void _close([Object? error, StackTrace? stackTrace]) {
    stop();
    if (error != null) {
      _controller.addError(error, stackTrace);
    }
    unawaited(_controller.close());
  }

  static bool _isTransient(Object error) =>
      error is NetworkFailure || error is UnavailableFailure;
}
