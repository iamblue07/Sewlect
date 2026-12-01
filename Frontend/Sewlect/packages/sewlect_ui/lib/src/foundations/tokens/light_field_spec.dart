import 'dart:ui';

typedef LightPool = ({Offset center, Size radii, Color color});

final class LightFieldSpec {
  const new();

  List<LightPool> get pools => const [
    (
      center: Offset(0.08, 0.06),
      radii: Size(0.6, 0.4),
      color: Color(0xFFD6E5FF),
    ),
    (center: Offset(1, 0.42), radii: Size(0.5, 0.35), color: Color(0xFFDAF1FF)),
    (center: Offset(0.3, 1), radii: Size(0.7, 0.4), color: Color(0xFFDCE4FF)),
  ];

  double get poolFadeStop => 0.7;
  double get gridSpacing => 24;
  double get gridLineWidth => 1;
  double get gridOpacity => 0.06;
}
