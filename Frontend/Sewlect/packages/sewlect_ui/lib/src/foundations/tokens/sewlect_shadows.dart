import 'package:flutter/painting.dart';

final class SewlectShadows {
  const new();

  BoxShadow get resting => const BoxShadow(
    color: Color.fromRGBO(10, 42, 128, 0.4),
    offset: Offset(0, 14),
    blurRadius: 34,
    spreadRadius: -16,
  );

  BoxShadow get floating => const BoxShadow(
    color: Color.fromRGBO(10, 42, 128, 0.5),
    offset: Offset(0, 16),
    blurRadius: 34,
    spreadRadius: -16,
  );

  BoxShadow get raised => const BoxShadow(
    color: Color.fromRGBO(10, 42, 128, 0.4),
    offset: Offset(0, 6),
    blurRadius: 16,
    spreadRadius: -10,
  );

  BoxShadow get actionGlow => const BoxShadow(
    color: Color.fromRGBO(47, 107, 255, 0.8),
    offset: Offset(0, 10),
    blurRadius: 22,
    spreadRadius: -10,
  );

  BoxShadow get selectedGlow => const BoxShadow(
    color: Color.fromRGBO(47, 107, 255, 0.9),
    offset: Offset(0, 6),
    blurRadius: 14,
    spreadRadius: -8,
  );

  BoxShadow get acrylic => const BoxShadow(
    color: Color.fromRGBO(47, 107, 255, 0.8),
    offset: Offset(0, 6),
    blurRadius: 12,
    spreadRadius: -6,
  );

  BoxShadow get pin => const BoxShadow(
    color: Color.fromRGBO(10, 42, 128, 0.45),
    offset: Offset(0, 3),
    blurRadius: 5,
  );

  BoxShadow get tape => const BoxShadow(
    color: Color.fromRGBO(10, 42, 128, 0.5),
    offset: Offset(0, 4),
    blurRadius: 12,
    spreadRadius: -8,
  );

  BoxShadow get orbGlow => const BoxShadow(
    color: Color.fromRGBO(79, 150, 255, 0.65),
    blurRadius: 14,
  );

  BoxShadow get orbShade => const BoxShadow(
    color: Color.fromRGBO(10, 30, 120, 0.35),
    offset: Offset(0, -3),
    blurRadius: 8,
  );

  BoxShadow get glassHighlight =>
      const BoxShadow(color: Color(0xFFFFFFFF), offset: Offset(0, 1));

  BoxShadow get actionHighlight => const BoxShadow(
    color: Color.fromRGBO(255, 255, 255, 0.35),
    offset: Offset(0, 1),
  );

  BoxShadow get soft => const BoxShadow(
    color: Color.fromRGBO(10, 42, 128, 0.35),
    offset: Offset(0, 6),
    blurRadius: 16,
    spreadRadius: -10,
  );

  BoxShadow get compactGlow => const BoxShadow(
    color: Color.fromRGBO(47, 107, 255, 0.9),
    offset: Offset(0, 8),
    blurRadius: 16,
    spreadRadius: -8,
  );

  BoxShadow get thumb => const BoxShadow(
    color: Color.fromRGBO(10, 42, 128, 0.4),
    offset: Offset(0, 4),
    blurRadius: 12,
    spreadRadius: -6,
  );

  BoxShadow get progressGlow =>
      const BoxShadow(color: Color.fromRGBO(79, 150, 255, 0.6), blurRadius: 10);
}
