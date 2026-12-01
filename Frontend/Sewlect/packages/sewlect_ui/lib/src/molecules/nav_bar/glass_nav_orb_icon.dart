import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon_name.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/orb/ai_orb.dart';

class GlassNavOrbIcon extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    return AiOrb(
      size: theme.navBar.orbSize,
      child: SewlectIcon(
        SewlectIconName.spark,
        size: theme.navBar.orbIconSize,
        color: theme.colors.white,
      ),
    );
  }
}
