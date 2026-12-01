import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:sewlect_ui/src/foundations/tokens/css_linear_gradient.dart';

final class SewlectGradients {
  const new();

  Gradient get action => const CssLinearGradient(
    angle: 135,
    colors: [Color(0xFF4C86FF), Color(0xFF2F6BFF), Color(0xFF1C4FE0)],
    stops: [0, 0.45, 1],
  );

  Gradient get actionSoft => const CssLinearGradient(
    angle: 135,
    colors: [Color(0xFF4C86FF), Color(0xFF2F6BFF)],
  );

  Gradient get progress => const CssLinearGradient(
    angle: 90,
    colors: [Color(0xFF4C86FF), Color(0xFF6FD3FF)],
  );

  Gradient get acrylic => const CssLinearGradient(
    angle: 160,
    colors: [Color(0xFF78AAFF), Color(0xFF2F6BFF), Color(0xFF1C3FD0)],
    stops: [0, 0.55, 1],
  );

  Gradient get orb => RadialGradient(
    center: const Alignment(-0.32, -0.44),
    radius: _farthestCorner(0.34, 0.28),
    colors: const [
      Color(0xFFD8F6FF),
      Color(0xFF7FD4FF),
      Color(0xFF4C86FF),
      Color(0xFF1C3FD0),
    ],
    stops: const [0, 0.22, 0.55, 1],
  );

  Gradient get wordmark => const CssLinearGradient(
    angle: 90,
    colors: [Color(0xFF0A2A80), Color(0xFF2F6BFF)],
  );

  Gradient get markStroke => const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6FD3FF), Color(0xFF2F6BFF), Color(0xFF0A2A80)],
    stops: [0, 0.5, 1],
  );

  Gradient get markTile => const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF7FD4FF), Color(0xFF2F6BFF), Color(0xFF0A2A80)],
    stops: [0, 0.45, 1],
  );

  static double _farthestCorner(double x, double y) {
    final dx = math.max(x, 1 - x);
    final dy = math.max(y, 1 - y);
    return math.sqrt(dx * dx + dy * dy);
  }
}
