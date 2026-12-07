import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/atoms/icon_button/sewlect_icon_button.dart';
import 'package:sewlect_ui/src/foundations/haptics/sewlect_haptic_feedback.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon_name.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/molecules/engagement_bar/engagement_toggle.dart';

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
        EngagementToggle(
          icon: SewlectIconName.heart,
          on: liked,
          action: SewlectHapticAction.like,
          flourish: EngagementFlourish.stitchRing,
          label: likeLabel,
          count: likeCount,
          countBelow: vertical,
          onPressed: onLike,
        ),
        SizedBox.square(dimension: theme.spacing.s16),
        EngagementToggle(
          icon: SewlectIconName.bookmark,
          on: saved,
          action: SewlectHapticAction.save,
          flourish: EngagementFlourish.pinDrop,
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
