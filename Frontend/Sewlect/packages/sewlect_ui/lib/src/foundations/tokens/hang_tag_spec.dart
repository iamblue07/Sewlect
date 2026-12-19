import 'package:flutter/painting.dart';

final class HangTagSpec {
  const new();

  double get width => 120;
  double get topPadding => 30;
  double get horizontalPadding => 12;
  double get bottomPadding => 12;
  double get priceRingGap => 8;
  double get ringCaptionGap => 7;
  double get notchStart => 0.24;
  double get notchDrop => 0.15;
  double get bottomRadius => 18;
  double get stitchTop => 26;
  double get stitchInset => 6;
  double get stitchRadius => 10;
  double get eyeletTop => 10;
  double get eyeletDiameter => 12;
  double get eyeletHaloWidth => 3;
  double get eyeletRimWidth => 1;

  /// The most the tag's text follows the person's text size: the tag is a
  /// label of a set width.
  double get maxTextScale => 1.3;

  /// The tag's own swing on its eyelet, in radians per second, and its
  /// damping ratio. The tag follows the swing of what it hangs from: with a
  /// frequency a few times the swing's it follows closely but flicks past at
  /// the end of each swing, and a smaller ratio flicks more.
  double get hingeFrequency => 21;
  double get hingeDamping => 0.4;

  double get horizontalStartPadding => 30;
  double get horizontalEndPadding => 14;
  double get horizontalVerticalPadding => 8;
  double get horizontalNotchDepth => 16;
  double get horizontalRadius => 16;
  double get horizontalEyeletStart => 12;
  double get horizontalContentGap => 10;

  double get eyeletCenterY => eyeletTop + eyeletDiameter / 2;

  Color get eyeletHalo => const Color(0xFFE7ECF5);
  Color get eyeletRim => const Color(0xFF9DA9C2);

  BoxShadow get highlight => const BoxShadow(
    color: Color.fromRGBO(255, 255, 255, 0.6),
    offset: Offset(0, 1),
  );
}
