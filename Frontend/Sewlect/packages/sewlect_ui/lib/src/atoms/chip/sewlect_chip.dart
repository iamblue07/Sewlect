import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/haptics/sewlect_haptic_feedback.dart';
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
       _selectable = true;

  const new action({required this.label, required this.onPressed, super.key})
    : selected = false,
      onChanged = null,
      _selectable = false;

  final String label;
  final bool selected;
  final ValueChanged<bool>? onChanged;
  final VoidCallback? onPressed;
  final bool _selectable;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.chip;
    final colors = theme.colors;
    final stitch = theme.stitch;
    final outline = RoundedRectOutline(theme.radii.chip);
    final motion = context.sewlectMotion;
    final onChanged = this.onChanged;

    return SewlectPressable(
      onPressed: _selectable
          ? (onChanged == null ? null : () => onChanged(!selected))
          : onPressed,
      outline: outline,
      selected: _selectable ? selected : null,
      haptic: _selectable
          ? SewlectHapticFeedback.selection
          : SewlectHapticFeedback.none,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: selected ? 1 : 0),
        duration: motion.duration(SewlectDuration.short),
        curve: motion.curve,
        builder: (context, t, _) => Stack(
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
                  vertical: spec.verticalPadding,
                ),
                child: Text(
                  label,
                  style: theme.text.label.copyWith(
                    color: Color.lerp(colors.deepBlue, colors.white, t),
                  ),
                  maxLines: 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
