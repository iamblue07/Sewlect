import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/atoms/icon_button/sewlect_icon_button.dart';
import 'package:sewlect_ui/src/foundations/haptics/sewlect_haptic_feedback.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon_name.dart';
import 'package:sewlect_ui/src/foundations/interaction/sewlect_pressable.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';

class EngagementBar extends StatelessWidget {
  const new({
    required this.liked,
    required this.saved,
    required this.likeCount,
    required this.likeLabel,
    required this.saveLabel,
    required this.onLike,
    required this.onSave,
    this.shareLabel,
    this.onShare,
    this.axis = Axis.horizontal,
    super.key,
  }) : assert(
         onShare == null || shareLabel != null,
         'A share button needs a label.',
       );

  final bool liked;
  final bool saved;
  final int likeCount;
  final String likeLabel;
  final String saveLabel;
  final VoidCallback? onLike;
  final VoidCallback? onSave;
  final String? shareLabel;
  final VoidCallback? onShare;
  final Axis axis;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final vertical = axis == Axis.vertical;
    final onShare = this.onShare;
    final shareLabel = this.shareLabel;
    return Flex(
      direction: axis,
      mainAxisSize: MainAxisSize.min,
      children: [
        _Toggle(
          icon: SewlectIconName.heart,
          on: liked,
          label: likeLabel,
          count: likeCount,
          countBelow: vertical,
          onPressed: onLike,
        ),
        SizedBox.square(dimension: theme.spacing.s16),
        _Toggle(
          icon: SewlectIconName.bookmark,
          on: saved,
          label: saveLabel,
          onPressed: onSave,
        ),
        if (onShare != null && shareLabel != null) ...[
          SizedBox.square(dimension: theme.spacing.s16),
          SewlectIconButton.plain(
            icon: SewlectIconName.share,
            semanticLabel: shareLabel,
            onPressed: onShare,
          ),
        ],
      ],
    );
  }
}

class _Toggle extends StatelessWidget {
  const new({
    required this.icon,
    required this.on,
    required this.label,
    required this.onPressed,
    this.count,
    this.countBelow = false,
  });

  final SewlectIconName icon;
  final bool on;
  final String label;
  final int? count;
  final bool countBelow;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final color = on ? theme.colors.azure : theme.colors.ink;
    final count = this.count;
    return SewlectPressable(
      onPressed: onPressed,
      outline: RoundedRectOutline(theme.radii.pill),
      label: label,
      toggled: on,
      haptic: SewlectHapticFeedback.selection,
      child: Flex(
        direction: countBelow ? Axis.vertical : Axis.horizontal,
        mainAxisSize: MainAxisSize.min,
        children: [
          SewlectIcon(
            icon,
            filled: on,
            size: theme.iconButton.plainIconSize,
            color: color,
          ),
          if (count != null) ...[
            SizedBox.square(dimension: theme.iconButton.countGap),
            Text(
              '$count',
              style: theme.text.labelStrong.copyWith(color: color),
            ),
          ],
        ],
      ),
    );
  }
}
