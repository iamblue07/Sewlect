import 'package:flutter/foundation.dart';

final class HangTagController extends ChangeNotifier {
  double _lastPeak = 0;
  final ValueNotifier<double> _swing = ValueNotifier(0);

  double get lastPeak => _lastPeak;

  bool get attached => hasListeners;

  /// How far the tag is swung from its rest, in degrees, as it moves. A grid
  /// listens to it so the thread the tag hangs from swings with it.
  ValueListenable<double> get swingDegrees => _swing;

  void push(double peakDegrees) {
    _lastPeak = peakDegrees;
    notifyListeners();
  }

  double get swing => _swing.value;

  /// Set by the tag each time its angle changes.
  set swing(double degrees) => _swing.value = degrees;

  @override
  void dispose() {
    _swing.dispose();
    super.dispose();
  }
}
