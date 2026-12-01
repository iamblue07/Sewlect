import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/motion/sewlect_motion.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_theme.dart';

extension SewlectContext on BuildContext {
  SewlectTheme get sewlect => SewlectTheme.of(this);

  SewlectMotion get sewlectMotion => SewlectMotion.of(this);
}
