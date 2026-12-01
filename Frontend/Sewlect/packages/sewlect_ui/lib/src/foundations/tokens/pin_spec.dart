import 'dart:math' as math;

import 'package:flutter/painting.dart';

final class PinSpec {
  const new();

  double get headSize => 14;
  double get needleWidth => 1.6;
  double get needleLength => 10;
  Offset get needleOrigin => const Offset(6, 12);
  double get needleAngle => 18 * math.pi / 180;
  Color get needleColor => const Color(0xFF9DA9C2);

  Gradient get head => RadialGradient(
    center: const Alignment(-0.3, -0.4),
    radius: math.sqrt(0.65 * 0.65 + 0.7 * 0.7),
    colors: const [Color(0xFFBFE9FF), Color(0xFF2F6BFF), Color(0xFF0A2A80)],
    stops: const [0, 0.6, 1],
  );
}
