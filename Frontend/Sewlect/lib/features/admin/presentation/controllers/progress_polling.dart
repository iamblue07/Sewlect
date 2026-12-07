import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/polling/poll_cadence.dart';
import 'package:sewlect/core/polling/poller.dart';

/// Follows something that changes while it runs, such as a job.
///
/// It polls at the fast cadence while the thing keeps changing, and lets the
/// cadence back off once a minute passes without a change. The first change
/// after that starts the fast cadence again.
final class ProgressPolling<T> {
  new({
    required this._foreground,
    required this._fetch,
    required this._isFinished,
    required this._fingerprint,
    required this._onResult,
    this.cadence = PollCadence.adminJobs,
    this.onError,
  });

  final ValueListenable<bool> _foreground;
  final Future<T> Function() _fetch;
  final bool Function(T result) _isFinished;
  final Object? Function(T result) _fingerprint;
  final void Function(T result) _onResult;
  final PollCadence cadence;
  final void Function(Object error)? onError;

  StreamSubscription<T>? _subscription;
  Timer? _restart;
  late DateTime _streamStartedAt;
  Object? _last;
  bool _stopped = true;

  bool get running => !_stopped;

  void start() {
    if (!_stopped) {
      return;
    }
    _stopped = false;
    _last = null;
    _listen();
  }

  void stop() {
    _stopped = true;
    _restart?.cancel();
    _restart = null;
    unawaited(_subscription?.cancel());
    _subscription = null;
  }

  void _listen() {
    unawaited(_subscription?.cancel());
    _streamStartedAt = clock.now();
    _subscription = Poller(foreground: _foreground)
        .poll<T>(fetch: _fetch, isTerminal: _isFinished, cadence: cadence)
        .listen(_onData, onError: _onFailure);
  }

  void _onData(T result) {
    if (_stopped) {
      return;
    }
    _onResult(result);
    final next = _fingerprint(result);
    final changed = _last != null && next != _last;
    _last = next;
    final slowed =
        clock.now().difference(_streamStartedAt) >= cadence.backOffAfter;
    if (changed && slowed && !_isFinished(result)) {
      _restartSoon();
    }
  }

  void _onFailure(Object error) {
    if (_stopped) {
      return;
    }
    if (error is TimedOutFailure) {
      _listen();
      return;
    }
    onError?.call(error);
  }

  void _restartSoon() {
    unawaited(_subscription?.cancel());
    _subscription = null;
    _restart?.cancel();
    _restart = Timer(cadence.initialInterval, () {
      _restart = null;
      if (!_stopped) {
        _listen();
      }
    });
  }
}
