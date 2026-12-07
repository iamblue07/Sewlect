import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/atoms/button/button_progress_line.dart';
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

enum _ButtonKind { primary, secondary, danger, text }

class SewlectButton extends StatelessWidget {
  const new primary({
    required this.label,
    required this.onPressed,
    this.icon,
    this.size = SewlectButtonSize.regular,
    this.expand = false,
    this.busy = false,
    this.busyLabel,
    this.hapticAction,
    super.key,
  }) : _kind = _ButtonKind.primary,
       progressValue = null,
       flush = false;

  const new progress({
    required this.label,
    required double value,
    required this.onPressed,
    this.size = SewlectButtonSize.regular,
    this.expand = false,
    super.key,
  }) : _kind = _ButtonKind.primary,
       progressValue = value,
       icon = null,
       busy = false,
       busyLabel = null,
       hapticAction = null,
       flush = false;

  const new secondary({
    required this.label,
    required this.onPressed,
    this.icon,
    this.size = SewlectButtonSize.regular,
    this.expand = false,
    this.busy = false,
    this.busyLabel,
    this.hapticAction,
    super.key,
  }) : _kind = _ButtonKind.secondary,
       progressValue = null,
       flush = false;

  const new danger({
    required this.label,
    required this.onPressed,
    this.icon,
    this.size = SewlectButtonSize.regular,
    this.expand = false,
    this.busy = false,
    this.busyLabel,
    this.hapticAction,
    super.key,
  }) : _kind = _ButtonKind.danger,
       progressValue = null,
       flush = false;

  const new text({
    required this.label,
    required this.onPressed,
    this.icon,
    this.size = SewlectButtonSize.regular,
    this.expand = false,
    this.flush = false,
    super.key,
  }) : _kind = _ButtonKind.text,
       progressValue = null,
       busy = false,
       busyLabel = null,
       hapticAction = null;

  final String label;
  final double? progressValue;
  final VoidCallback? onPressed;
  final SewlectIconName? icon;
  final SewlectButtonSize size;
  final bool expand;
  final bool busy;
  final String? busyLabel;
  final bool flush;

  /// What the press does, when more than a plain press. Primary buttons give
  /// the plain press haptic by default; the others give none.
  final SewlectHapticAction? hapticAction;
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
            _ButtonKind.secondary || _ButtonKind.danger => colors.deepBlue,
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
          child: progressValue == null
              ? Text(
                  label,
                  style: style,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                )
              : FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label, style: style, maxLines: 1),
                ),
        ),
      ],
    );

    final body = compact
        ? Padding(
            padding: EdgeInsets.symmetric(
              horizontal: flush ? 0 : spec.compactHorizontalPadding,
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
                  horizontal: flush
                      ? 0
                      : progressValue == null
                      ? spec.horizontalPadding
                      : spec.progressHorizontalPadding,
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
      haptic:
          hapticAction?.feedback ??
          (_kind == _ButtonKind.primary
              ? SewlectHapticAction.press.feedback
              : SewlectHapticFeedback.none),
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
              child: switch (progressValue) {
                final value? => Stack(
                  children: [
                    child,
                    Positioned(
                      left: spec.progressInset,
                      right: spec.progressInset,
                      bottom: spec.progressBottom,
                      child: ButtonProgressLine(value: value),
                    ),
                  ],
                ),
                null => child,
              },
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
      case _ButtonKind.danger:
        return CustomPaint(
          painter: OutlineSurfacePainter(
            outline: outline,
            color: colors.white.withValues(alpha: spec.secondaryFillOpacity),
            borderColor: colors.azure,
            borderWidth: spec.dangerBorderWidth,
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
        );
      case _ButtonKind.text:
        return child;
    }
  }
}
