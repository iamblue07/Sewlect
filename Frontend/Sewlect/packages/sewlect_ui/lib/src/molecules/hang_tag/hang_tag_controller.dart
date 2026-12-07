import 'package:flutter/foundation.dart';

final class HangTagController extends ChangeNotifier {
  double _lastPeak = 0;

  double get lastPeak => _lastPeak;

  bool get attached => hasListeners;

  void push(double peakDegrees) {
    _lastPeak = peakDegrees;
    notifyListeners();
  }
}
