import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/atoms/chip/sewlect_chip.dart';
import 'package:sewlect_ui/src/atoms/icon_button/sewlect_icon_button.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon_name.dart';
import 'package:sewlect_ui/src/foundations/interaction/sewlect_pressable.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/glass/glass_surface.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';

class HistoryRow extends StatelessWidget {
  const new({
    required this.title,
    required this.statusLabel,
    required this.date,
    required this.onPressed,
    required this.deleteLabel,
    required this.onDelete,
    this.active = false,
    super.key,
  });

  final String title;
  final String statusLabel;
  final String date;
  final VoidCallback onPressed;
  final String deleteLabel;
  final VoidCallback onDelete;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.stylist;

    return GlassSurface(
      radius: theme.radii.tile,
      compactStitch: true,
      padding: EdgeInsets.all(spec.historyPadding),
      child: Row(
        children: [
          Expanded(
            child: SewlectPressable(
              onPressed: onPressed,
              outline: RoundedRectOutline(theme.radii.smallTile),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.text.titleSmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: spec.historyGap),
                    Row(
                      children: [
                        SewlectChip.display(
                          label: statusLabel,
                          selected: active,
                        ),
                        SizedBox(width: theme.spacing.s8),
                        Text(date, style: theme.text.labelMuted),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(width: theme.spacing.s8),
          SewlectIconButton.plain(
            icon: SewlectIconName.trash,
            semanticLabel: deleteLabel,
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
