import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/haptics/sewlect_haptic_feedback.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon_name.dart';
import 'package:sewlect_ui/src/foundations/interaction/sewlect_pressable.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/foundations/tokens/sewlect_duration.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';
import 'package:sewlect_ui/src/materials/stitch/dashed_path_painter.dart';
import 'package:sewlect_ui/src/materials/surface/outline_shadow_painter.dart';
import 'package:sewlect_ui/src/materials/surface/outline_surface_painter.dart';

class SewlectChip extends StatelessWidget {
  const new selectable({
    required this.label,
    required this.selected,
    required this.onChanged,
    super.key,
  }) : onPressed = null,
       semanticLabel = null,
       _kind = _ChipKind.selectable;

  /// Something switched on or off. On shows a check; the caller's [label]
  /// says which state it is in. A [semanticLabel] replaces the label for a
  /// screen reader, which hears the state as well.
  const new toggle({
    required this.label,
    required this.selected,
    required this.onChanged,
    this.semanticLabel,
    super.key,
  }) : onPressed = null,
       _kind = _ChipKind.toggle;

  const new action({required this.label, required this.onPressed, super.key})
    : selected = false,
      onChanged = null,
      semanticLabel = null,
      _kind = _ChipKind.action;

  const new display({required this.label, this.selected = false, super.key})
    : onChanged = null,
      onPressed = null,
      semanticLabel = null,
      _kind = _ChipKind.display;

  const new removable({
    required this.label,
    required this.semanticLabel,
    required this.onPressed,
    super.key,
  }) : selected = true,
       onChanged = null,
       _kind = _ChipKind.removable;

  final String label;
  final bool selected;
  final ValueChanged<bool>? onChanged;
  final VoidCallback? onPressed;
  final String? semanticLabel;
  final _ChipKind _kind;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.chip;
    final colors = theme.colors;
    final stitch = theme.stitch;
    final outline = RoundedRectOutline(theme.radii.chip);
    final motion = context.sewlectMotion;
    final onChanged = this.onChanged;
    final removable = _kind == _ChipKind.removable;

    final body = TweenAnimationBuilder<double>(
      tween: Tween(end: selected ? 1 : 0),
      duration: motion.duration(SewlectDuration.short),
      curve: motion.curve,
      builder: (context, t, _) {
        final color = Color.lerp(colors.deepBlue, colors.white, t)!;
        final text = Text(
          label,
          style: theme.text.label.copyWith(color: color),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        );
        return Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: OutlineSurfacePainter(
                  outline: outline,
                  color: colors.white.withValues(alpha: spec.fillOpacity),
                ),
              ),
            ),
            if (t > 0)
              Positioned.fill(
                child: Opacity(
                  opacity: t,
                  child: CustomPaint(
                    painter: OutlineShadowPainter(
                      outline: outline,
                      shadows: [theme.shadows.selectedGlow],
                    ),
                    child: CustomPaint(
                      painter: OutlineSurfacePainter(
                        outline: outline,
                        gradient: theme.gradients.actionSoft,
                      ),
                    ),
                  ),
                ),
              ),
            CustomPaint(
              foregroundPainter: DashedPathPainter(
                pathFor: (size) =>
                    outline.insetPath(Offset.zero & size, stitch.fineWidth / 2),
                color: Color.lerp(
                  colors.azure.withValues(alpha: spec.edgeOpacity),
                  colors.white.withValues(alpha: spec.selectedEdgeOpacity),
                  t,
                )!,
                strokeWidth: stitch.fineWidth,
                dash: stitch.dash,
                gap: stitch.gap,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: spec.horizontalPadding,
                  vertical: removable
                      ? spec.compactVerticalPadding
                      : spec.verticalPadding,
                ),
                child: removable
                    ? ExcludeSemantics(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(child: text),
                            SizedBox(width: spec.removeIconGap),
                            Transform.rotate(
                              angle: math.pi / 4,
                              child: SewlectIcon(
                                SewlectIconName.plus,
                                size: spec.removeIconSize,
                                color: color,
                              ),
                            ),
                          ],
                        ),
                      )
                    : _kind == _ChipKind.toggle && selected
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SewlectIcon(
                            SewlectIconName.check,
                            size: spec.removeIconSize,
                            color: color,
                          ),
                          SizedBox(width: spec.removeIconGap),
                          Flexible(child: text),
                        ],
                      )
                    : text,
              ),
            ),
          ],
        );
      },
    );

    if (_kind == _ChipKind.display) {
      return body;
    }
    final selectable = _kind == _ChipKind.selectable;
    final toggle = _kind == _ChipKind.toggle;
    return SewlectPressable(
      onPressed: selectable || toggle
          ? (onChanged == null ? null : () => onChanged(!selected))
          : onPressed,
      outline: outline,
      label: semanticLabel,
      selected: selectable ? selected : null,
      toggled: toggle ? selected : null,
      haptic: switch (_kind) {
        _ChipKind.selectable ||
        _ChipKind.removable => SewlectHapticAction.select.feedback,
        _ChipKind.toggle => SewlectHapticAction.toggle.feedback,
        _ChipKind.action || _ChipKind.display => SewlectHapticFeedback.none,
      },
      child: semanticLabel == null
          ? body
          : ExcludeSemantics(child: body),
    );
  }
}

enum _ChipKind { selectable, toggle, action, display, removable }
