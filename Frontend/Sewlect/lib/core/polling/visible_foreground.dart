import 'package:flutter/foundation.dart';

final class VisibleForeground extends ValueNotifier<bool> {
  new(this._foreground) : super(_foreground.value) {
    _foreground.addListener(_update);
  }

  final ValueListenable<bool> _foreground;
  bool _visible = true;

  bool get visible => _visible;

  set visible(bool visible) {
    _visible = visible;
    _update();
  }

  void _update() => value = _visible && _foreground.value;

  @override
  void dispose() {
    _foreground.removeListener(_update);
    super.dispose();
  }
}
