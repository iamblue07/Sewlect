import 'dart:ui';

final class GlassSpec {
  const new();

  double get blurSigma => 20;
  double get saturation => 1.5;
  double get floatingFillOpacity => 0.66;
  double get restingFillOpacity => 0.55;
  double get fallbackFillOpacity => 0.85;
  double get borderWidth => 1;

  ImageFilter get floatingFilter => ImageFilter.compose(
    outer: ColorFilter.matrix(_saturationMatrix(saturation)),
    inner: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
  );

  static List<double> _saturationMatrix(double s) => [
    ...[0.213 + 0.787 * s, 0.715 - 0.715 * s, 0.072 - 0.072 * s, 0, 0],
    ...[0.213 - 0.213 * s, 0.715 + 0.285 * s, 0.072 - 0.072 * s, 0, 0],
    ...[0.213 - 0.213 * s, 0.715 - 0.715 * s, 0.072 + 0.928 * s, 0, 0],
    ...[0, 0, 0, 1, 0],
  ];
}
