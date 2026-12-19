import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';

/// A thread hung from a pin to a tag's eyelet, as a chain of beads on a
/// string: the pin end is fixed, the eyelet end is moved by the tag, and the
/// beads between are pulled along by their neighbours.
///
/// A rope that moved as one stiff piece with its tag would look cut out of
/// card. This one trails its end: when the tag swings the middle of the thread
/// lags behind and bows, ripples run back up to the pin when the tag turns,
/// and they die away a moment after the tag has stopped. The thread comes to
/// rest exactly on its resting curve.
///
/// Each bead's displacement `u` from that curve follows the wave equation of a
/// string, `u'' = c² (u[i-1] + u[i+1] - 2 u[i]) - damping u'`, with the pin
/// end held at zero and the eyelet end held at the tag's displacement. It is
/// stepped with semi-implicit Euler in small fixed steps, which keeps it
/// stable at any frame rate.
final class RopeChain extends ChangeNotifier {
  new({this.segments = 12})
    : _rest = List.filled(segments + 1, Offset.zero),
      _offset = List.filled(segments + 1, Offset.zero),
      _speed = List.filled(segments + 1, Offset.zero);

  final int segments;

  final List<Offset> _rest;
  final List<Offset> _offset;
  final List<Offset> _speed;

  Offset _pin = Offset.zero;
  Offset _eyelet = Offset.zero;
  Offset _fromControl = Offset.zero;
  Offset _toControl = Offset.zero;
  double _waveSpeed = 40;
  double _damping = 3.5;
  bool _atRest = true;

  /// The longest step taken in one go, in seconds.
  static const double _maxStep = 1 / 240;

  /// Whether every bead sits on the resting curve and nothing moves.
  bool get atRest => _atRest;

  /// Where the thread rests: a cubic from [pin] to [eyelet], with its control
  /// points given relative to its ends.
  void configure({
    required Offset pin,
    required Offset eyelet,
    required Offset fromControl,
    required Offset toControl,
    required double waveSpeed,
    required double damping,
  }) {
    _waveSpeed = waveSpeed;
    _damping = damping;
    if (pin == _pin &&
        eyelet == _eyelet &&
        fromControl == _fromControl &&
        toControl == _toControl) {
      return;
    }
    _pin = pin;
    _eyelet = eyelet;
    _fromControl = fromControl;
    _toControl = toControl;
    for (var index = 0; index <= segments; index++) {
      _rest[index] = _onCurve(index / segments);
      _offset[index] = Offset.zero;
      _speed[index] = Offset.zero;
    }
    _atRest = true;
  }

  Offset _onCurve(double t) {
    final p0 = _pin;
    final p1 = _pin + _fromControl;
    final p2 = _eyelet + _toControl;
    final p3 = _eyelet;
    final u = 1 - t;
    return p0 * (u * u * u) +
        p1 * (3 * u * u * t) +
        p2 * (3 * u * t * t) +
        p3 * (t * t * t);
  }

  /// Moves the thread on by [seconds], with the eyelet end held at
  /// [eyeletOffset] from where it rests. Returns whether it still moves.
  bool advance(double seconds, Offset eyeletOffset) {
    final last = segments;
    final pull = _waveSpeed * _waveSpeed;
    var remaining = seconds;
    while (remaining > 0) {
      final step = math.min(remaining, _maxStep);
      remaining -= step;
      _offset[last] = eyeletOffset;
      for (var index = 1; index < last; index++) {
        final bend =
            _offset[index - 1] + _offset[index + 1] - _offset[index] * 2;
        _speed[index] += (bend * pull - _speed[index] * _damping) * step;
      }
      for (var index = 1; index < last; index++) {
        _offset[index] += _speed[index] * step;
      }
    }
    _offset[last] = eyeletOffset;

    var moving = eyeletOffset.distance > _restTolerance;
    for (var index = 1; index < last; index++) {
      if (_speed[index].distance > _speedTolerance ||
          _offset[index].distance > _restTolerance) {
        moving = true;
      }
    }
    if (!moving) {
      // Close enough: land exactly on the resting curve.
      for (var index = 0; index <= last; index++) {
        _offset[index] = Offset.zero;
        _speed[index] = Offset.zero;
      }
    }
    _atRest = !moving;
    notifyListeners();
    return moving;
  }

  /// Whether the beads have stopped relative to the eyelet, which may itself
  /// be held away from its rest. The thread is then a steady shape.
  bool get steady {
    for (var index = 1; index < segments; index++) {
      if (_speed[index].distance > _speedTolerance) {
        return false;
      }
    }
    return true;
  }

  static const double _restTolerance = 0.02;
  static const double _speedTolerance = 0.2;

  /// Where bead [index] is, from 0 at the pin to [segments] at the eyelet.
  Offset bead(int index) => _rest[index] + _offset[index];

  /// The thread as a path. On its resting curve it is the exact cubic; moving,
  /// a smooth curve through the beads.
  Path path() {
    final path = Path()..moveTo(_pin.dx, _pin.dy);
    if (_atRest) {
      final p1 = _pin + _fromControl;
      final p2 = _eyelet + _toControl;
      return path..cubicTo(p1.dx, p1.dy, p2.dx, p2.dy, _eyelet.dx, _eyelet.dy);
    }
    for (var index = 1; index < segments; index++) {
      final here = bead(index);
      final middle = (here + bead(index + 1)) / 2;
      path.quadraticBezierTo(here.dx, here.dy, middle.dx, middle.dy);
    }
    final end = bead(segments);
    return path..lineTo(end.dx, end.dy);
  }
}
