import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/haptics/sewlect_haptic_feedback.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon_name.dart';
import 'package:sewlect_ui/src/foundations/interaction/sewlect_pressable.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/orb/shimmering_orb.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';

class SewlectOrbButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    required this.size,
    required this.iconSize,
    this.busy = false,
    this.busyLabel,
    super.key,
  });

  final SewlectIconName icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final double size;
  final double iconSize;
  final bool busy;
  final String? busyLabel;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;

    return SewlectPressable(
      onPressed: onPressed,
      outline: RoundedRectOutline(theme.radii.pill),
      label: semanticLabel,
      haptic: SewlectHapticAction.select.feedback,
      busy: busy,
      busyLabel: busyLabel,
      child: ShimmeringOrb(
        size: size,
        shimmering: busy,
        child: SewlectIcon(icon, size: iconSize, color: theme.colors.white),
      ),
    );
  }
}
