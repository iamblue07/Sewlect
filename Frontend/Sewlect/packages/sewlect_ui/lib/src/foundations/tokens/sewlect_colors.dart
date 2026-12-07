import 'package:flutter/painting.dart';

final class SewlectColors {
  const new();

  Color get white => const Color(0xFFFFFFFF);
  Color get canvas => const Color(0xFFF7FAFF);
  Color get ice => const Color(0xFFEEF4FF);
  Color get mist => const Color(0xFFC9DBFF);
  Color get cyanLight => const Color(0xFF6FD3FF);
  Color get azure => const Color(0xFF2F6BFF);
  Color get deepBlue => const Color(0xFF0A2A80);
  Color get ink => const Color(0xFF0B1638);
  Color get muted => const Color(0xFF5D6B92);

  /// The one red: a failure's reason, or a warning before something costly.
  Color get error => const Color(0xFFB3261E);
  Color get seam => azure.withValues(alpha: 0.3);
  Color get transparent => const Color(0x00000000);
}
