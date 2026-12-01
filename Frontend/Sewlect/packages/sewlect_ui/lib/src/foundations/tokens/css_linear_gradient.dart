import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

class CssLinearGradient extends LinearGradient {
  const new({required this.angle, required super.colors, super.stops});

  final double angle;

  @override
  Shader createShader(Rect rect, {TextDirection? textDirection}) {
    final radians = angle * math.pi / 180;
    final direction = Offset(math.sin(radians), -math.cos(radians));
    final length =
        (rect.width * math.sin(radians)).abs() +
        (rect.height * math.cos(radians)).abs();
    final half = direction * (length / 2);
    return ui.Gradient.linear(
      rect.center - half,
      rect.center + half,
      colors,
      stops ??
          List<double>.generate(
            colors.length,
            (index) => index / (colors.length - 1),
          ),
      tileMode,
    );
  }

  @override
  CssLinearGradient scale(double factor) => CssLinearGradient(
    angle: angle,
    colors: [for (final color in colors) Color.lerp(null, color, factor)!],
    stops: stops,
  );

  @override
  bool operator ==(Object other) =>
      other is CssLinearGradient && other.angle == angle && super == other;

  @override
  int get hashCode => Object.hash(angle, super.hashCode);
}
