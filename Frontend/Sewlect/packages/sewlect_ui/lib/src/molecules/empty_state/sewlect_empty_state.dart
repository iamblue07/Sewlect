import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/atoms/button/sewlect_button.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon_name.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';

class SewlectEmptyState extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final SewlectIconName icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final actionLabel = this.actionLabel;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: SewlectIcon(
            icon,
            size: theme.emptyState.iconSize,
            color: theme.colors.muted,
          ),
        ),
        SizedBox(height: spacing.s16),
        Text(title, style: theme.text.title, textAlign: TextAlign.center),
        SizedBox(height: spacing.s8),
        Text(message, style: theme.text.bodyMuted, textAlign: TextAlign.center),
        if (actionLabel != null) ...[
          SizedBox(height: spacing.s20),
          SewlectButton.secondary(label: actionLabel, onPressed: onAction),
        ],
      ],
    );
  }
}
