import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon_name.dart';
import 'package:sewlect_ui/src/foundations/interaction/sewlect_pressable.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';
import 'package:sewlect_ui/src/molecules/list_row/sewlect_list_row_tone.dart';
import 'package:sewlect_ui/src/molecules/list_row/sewlect_list_row_trailing.dart';

class SewlectListRow extends StatelessWidget {
  const new({
    required this.label,
    this.value,
    this.leading,
    this.trailing = SewlectListRowTrailing.chevron,
    this.trailingSemanticLabel,
    this.tone = SewlectListRowTone.normal,
    this.onPressed,
    this.enabled = true,
    super.key,
  });

  final String label;
  final String? value;
  final SewlectIconName? leading;
  final SewlectListRowTrailing trailing;
  final String? trailingSemanticLabel;
  final SewlectListRowTone tone;
  final VoidCallback? onPressed;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.profile;
    final colors = theme.colors;
    final danger = tone == SewlectListRowTone.danger;
    final value = this.value;
    final radius = theme.radii.smallTile;
    final strong = theme.text.body.copyWith(
      color: danger ? colors.deepBlue : colors.ink,
    );

    final trailingIcon = switch (trailing) {
      SewlectListRowTrailing.chevron => SewlectIconName.chev,
      SewlectListRowTrailing.lock => SewlectIconName.lock,
      SewlectListRowTrailing.none => null,
    };

    Widget content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: spec.rowMinHeight),
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: spec.rowVerticalPadding,
          horizontal: danger ? spec.dangerHorizontalPadding : 0,
        ),
        child: Row(
          children: [
            if (leading case final leading?) ...[
              SewlectIcon(
                leading,
                size: spec.rowIconSize,
                color: danger ? colors.deepBlue : colors.muted,
              ),
              SizedBox(width: spec.rowIconGap),
            ],
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: value == null ? strong : theme.text.labelMuted,
                  ),
                  if (value != null) ...[
                    SizedBox(height: spec.rowValueGap),
                    Text(
                      value,
                      style: theme.text.tapeValue,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            if (trailingIcon != null) ...[
              SizedBox(width: theme.spacing.s8),
              SewlectIcon(
                trailingIcon,
                size: theme.icon.inlineSize,
                color: colors.muted,
                semanticLabel: trailingSemanticLabel,
              ),
            ],
          ],
        ),
      ),
    );

    if (danger) {
      content = DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(
            color: colors.azure,
            width: spec.dangerBorderWidth,
          ),
          borderRadius: BorderRadius.circular(radius),
        ),
        child: content,
      );
    }

    content = SizedBox(width: double.infinity, child: content);

    if (onPressed == null && enabled) {
      return MergeSemantics(child: content);
    }
    return SewlectPressable(
      onPressed: enabled ? onPressed : null,
      outline: RoundedRectOutline(radius),
      child: content,
    );
  }
}
