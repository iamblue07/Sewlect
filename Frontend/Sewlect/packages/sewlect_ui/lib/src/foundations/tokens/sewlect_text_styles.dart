import 'package:flutter/painting.dart';
import 'package:sewlect_ui/src/foundations/sewlect_package.dart';
import 'package:sewlect_ui/src/foundations/tokens/sewlect_colors.dart';

final class SewlectTextStyles {
  const new();

  static const _colors = SewlectColors();

  String get syne => 'Syne';
  String get archivo => 'Archivo';
  String get inter => 'Inter';

  List<double> get scale => const [31, 24, 20, 17, 15, 13.5, 12, 10.5];

  double get wordmarkSize => 23;
  double get wordmarkTracking => -0.4 / 23;

  TextStyle get display => _syne(31, tracking: -0.02);
  TextStyle get headline => _syne(24, tracking: -0.02);
  TextStyle get title => _syne(20, tracking: -0.01);
  TextStyle get titleSmall => _syne(17, tracking: -0.01);
  TextStyle get priceSmall => _syne(13.5, tracking: -0.01);

  TextStyle get bodyLarge => _inter(15, 400);
  TextStyle get body => _inter(13.5, 400);
  TextStyle get label => _inter(12, 550);
  TextStyle get labelStrong => _inter(12, 650);
  TextStyle get caption => _inter(10.5, 600);
  TextStyle get button => _inter(15, 650);
  TextStyle get buttonCompact => _inter(13.5, 650);
  TextStyle get segment => _inter(13.5, 650);

  TextStyle get bodyLargeMuted => bodyLarge.copyWith(color: _colors.muted);
  TextStyle get bodyMuted => body.copyWith(color: _colors.muted);
  TextStyle get labelMuted => label.copyWith(color: _colors.muted);
  TextStyle get labelStrongMuted => labelStrong.copyWith(color: _colors.muted);

  TextStyle get tapeNumerals =>
      _archivo(10.5, width: 75, weight: 700, color: _colors.deepBlue);

  TextStyle get tapeValue =>
      _archivo(15, width: 75, weight: 700, color: _colors.deepBlue);

  TextStyle wordmark(double size) => _archivo(
    size,
    width: 125,
    weight: 800,
    color: _colors.deepBlue,
    letterSpacing: size * wordmarkTracking,
  );

  TextStyle _syne(double size, {required double tracking}) => TextStyle(
    fontFamily: syne,
    package: sewlectUiPackage,
    fontSize: size,
    fontWeight: FontWeight.w700,
    letterSpacing: size * tracking,
    color: _colors.ink,
  );

  TextStyle _inter(double size, double weight) => TextStyle(
    fontFamily: inter,
    package: sewlectUiPackage,
    fontSize: size,
    fontWeight: _nearestWeight(weight),
    fontVariations: [FontVariation.weight(weight)],
    color: _colors.ink,
  );

  TextStyle _archivo(
    double size, {
    required double width,
    required double weight,
    required Color color,
    double? letterSpacing,
  }) => TextStyle(
    fontFamily: archivo,
    package: sewlectUiPackage,
    fontSize: size,
    fontWeight: _nearestWeight(weight),
    fontVariations: [FontVariation.width(width), FontVariation.weight(weight)],
    letterSpacing: letterSpacing,
    color: color,
  );

  static FontWeight _nearestWeight(double weight) =>
      FontWeight.values[((weight / 100).round() - 1).clamp(
        0,
        FontWeight.values.length - 1,
      )];
}
