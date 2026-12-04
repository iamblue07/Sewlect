import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/interaction/sewlect_pressable.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/orb/ai_orb.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';

class RailBubble extends StatelessWidget {
  const new({
    required this.label,
    required this.semanticLabel,
    required this.onPressed,
    super.key,
  });

  final String label;
  final String semanticLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.rail;
    final enabled = onPressed != null;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AiOrb(size: spec.bubbleOrbSize),
        SizedBox(height: spec.bubbleLabelGap),
        Text(
          label,
          style: theme.text.caption.copyWith(
            color: theme.colors.azure,
            fontSize: spec.bubbleLabelSize,
          ),
          maxLines: 1,
        ),
      ],
    );

    return SizedBox(
      width: spec.bubbleWidth,
      child: SewlectPressable(
        onPressed: onPressed,
        outline: RoundedRectOutline(theme.radii.pill),
        label: semanticLabel,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: spec.bubbleMinTarget,
            minHeight: math.max(
              spec.bubbleMinTarget,
              spec.bubbleOrbSize + spec.bubbleLabelGap,
            ),
          ),
          child: Opacity(
            opacity: enabled ? 1 : spec.bubbleDisabledOpacity,
            child: content,
          ),
        ),
      ),
    );
  }
}
