import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/atoms/button/sewlect_button_size.dart';
import 'package:sewlect_ui/src/foundations/haptics/sewlect_haptic_feedback.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon_name.dart';
import 'package:sewlect_ui/src/foundations/interaction/sewlect_pressable.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_theme.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';
import 'package:sewlect_ui/src/materials/stitch/running_stitch.dart';
import 'package:sewlect_ui/src/materials/surface/outline_shadow_painter.dart';
import 'package:sewlect_ui/src/materials/surface/outline_surface_painter.dart';

enum _ButtonKind { primary, secondary, text }

class SewlectButton extends StatelessWidget {
  const new primary({
    required this.label,
    required this.onPressed,
    this.icon,
    this.size = SewlectButtonSize.regular,
    this.expand = false,
    this.busy = false,
    this.busyLabel,
    super.key,
  }) : _kind = _ButtonKind.primary;

  const new secondary({
    required this.label,
    required this.onPressed,
    this.icon,
    this.size = SewlectButtonSize.regular,
    this.expand = false,
    this.busy = false,
    this.busyLabel,
    super.key,
  }) : _kind = _ButtonKind.secondary;

  const new text({
    required this.label,
    required this.onPressed,
    this.icon,
    this.size = SewlectButtonSize.regular,
    this.expand = false,
    super.key,
  }) : _kind = _ButtonKind.text,
       busy = false,
       busyLabel = null;

  final String label;
  final VoidCallback? onPressed;
  final SewlectIconName? icon;
  final SewlectButtonSize size;
  final bool expand;
  final bool busy;
  final String? busyLabel;
  final _ButtonKind _kind;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.button;
    final colors = theme.colors;
    final compact = size == SewlectButtonSize.compact;
    final outline = RoundedRectOutline(theme.radii.pill);
    final style = (compact ? theme.text.buttonCompact : theme.text.button)
        .copyWith(
          color: switch (_kind) {
            _ButtonKind.primary => colors.white,
            _ButtonKind.secondary => colors.deepBlue,
            _ButtonKind.text => colors.azure,
          },
        );

    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon case final icon?) ...[
          SewlectIcon(
            icon,
            size: compact ? spec.compactIconSize : spec.iconSize,
            color: style.color,
          ),
          SizedBox(width: compact ? spec.compactGap : spec.gap),
        ],
        Flexible(
          child: Text(
            label,
            style: style,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    final body = compact
        ? Padding(
            padding: EdgeInsets.symmetric(
              horizontal: spec.compactHorizontalPadding,
              vertical: spec.compactVerticalPadding,
            ),
            child: content,
          )
        : ConstrainedBox(
            constraints: BoxConstraints(minHeight: spec.height),
            child: Center(
              widthFactor: expand ? null : 1,
              heightFactor: 1,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: spec.horizontalPadding,
                ),
                child: content,
              ),
            ),
          );

    return SewlectPressable(
      onPressed: onPressed,
      outline: outline,
      busy: busy,
      busyLabel: busyLabel,
      haptic: _kind == _ButtonKind.primary
          ? SewlectHapticFeedback.lightImpact
          : SewlectHapticFeedback.none,
      child: _surface(theme, outline, compact: compact, child: body),
    );
  }

  Widget _surface(
    SewlectTheme theme,
    RoundedRectOutline outline, {
    required bool compact,
    required Widget child,
  }) {
    final colors = theme.colors;
    final shadows = theme.shadows;
    final stitch = theme.stitch;
    final spec = theme.button;
    switch (_kind) {
      case _ButtonKind.primary:
        return CustomPaint(
          painter: OutlineShadowPainter(
            outline: outline,
            shadows: [if (compact) shadows.compactGlow else shadows.actionGlow],
          ),
          child: CustomPaint(
            painter: OutlineSurfacePainter(
              outline: outline,
              gradient: compact
                  ? theme.gradients.actionSoft
                  : theme.gradients.action,
              insetShadows: [if (!compact) shadows.actionHighlight],
            ),
            child: RunningStitch(
              outline: outline,
              inset: compact ? spec.compactStitchInset : stitch.compactInset,
              strokeWidth: compact ? spec.compactStitchWidth : stitch.fineWidth,
              color: colors.white.withValues(alpha: stitch.onGradientOpacity),
              running: busy,
              child: child,
            ),
          ),
        );
      case _ButtonKind.secondary:
        return CustomPaint(
          painter: OutlineShadowPainter(
            outline: outline,
            shadows: [shadows.soft],
          ),
          child: CustomPaint(
            painter: OutlineSurfacePainter(
              outline: outline,
              color: colors.white.withValues(alpha: spec.secondaryFillOpacity),
              borderColor: colors.white,
              borderWidth: spec.borderWidth,
            ),
            child: RunningStitch(
              outline: outline,
              inset: compact ? spec.compactStitchInset : stitch.compactInset,
              strokeWidth: compact ? spec.compactStitchWidth : stitch.fineWidth,
              color: colors.seam,
              running: busy,
              visible: false,
              child: child,
            ),
          ),
        );
      case _ButtonKind.text:
        return child;
    }
  }
}
