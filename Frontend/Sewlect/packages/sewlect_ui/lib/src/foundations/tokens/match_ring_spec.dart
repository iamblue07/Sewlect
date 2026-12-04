import 'dart:ui';

final class MatchRingSpec {
  const new();

  double get tickStepDegrees => 4;
  double get tickWidthDegrees => 1;
  double get innerRatio => 25 / 34;
  double get captionGap => 4;
  double get tagSize => 34;

  Color get acrylicTrack => const Color(0x47FFFFFF);
  Color get acrylicTick => const Color(0x2E0A2A80);
  Color get lightTrack => const Color(0xFFD6E2FF);
  Color get lightTick => const Color(0xB3FFFFFF);
}
