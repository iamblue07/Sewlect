import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon_name.dart';
import 'package:sewlect_ui/src/foundations/interaction/sewlect_pressable.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';
import 'package:sewlect_ui/src/materials/surface/outline_shadow_painter.dart';
import 'package:sewlect_ui/src/materials/surface/outline_surface_painter.dart';

class SewlectIconButton extends StatelessWidget {
  const new glass({
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.selectedIcon,
    this.selected = false,
    this.count,
    super.key,
  }) : _glass = true;

  const new plain({
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.selectedIcon,
    this.selected = false,
    this.count,
    super.key,
  }) : _glass = false;

  final SewlectIconName icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final SewlectIconName? selectedIcon;
  final bool selected;
  final int? count;
  final bool _glass;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.iconButton;
    final colors = theme.colors;
    final outline = RoundedRectOutline(theme.radii.pill);
    final showSelected = selected && selectedIcon != null;
    final color = showSelected ? colors.azure : colors.ink;
    final glyph = SewlectIcon(
      showSelected ? selectedIcon! : icon,
      filled: showSelected,
      size: _glass ? spec.glassIconSize : spec.plainIconSize,
      color: color,
    );

    final Widget visual;
    if (_glass) {
      visual = CustomPaint(
        painter: OutlineShadowPainter(
          outline: outline,
          shadows: [theme.shadows.raised],
        ),
        child: CustomPaint(
          painter: OutlineSurfacePainter(
            outline: outline,
            color: colors.white.withValues(alpha: spec.glassFillOpacity),
            borderColor: colors.white,
            borderWidth: spec.borderWidth,
          ),
          child: SizedBox.square(
            dimension: spec.glassSize,
            child: Center(child: glyph),
          ),
        ),
      );
    } else {
      visual = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          glyph,
          if (count case final count?) ...[
            SizedBox(width: spec.countGap),
            Text(
              '$count',
              style: theme.text.labelStrong.copyWith(color: color),
            ),
          ],
        ],
      );
    }

    return SewlectPressable(
      onPressed: onPressed,
      outline: outline,
      label: semanticLabel,
      toggled: selectedIcon == null ? null : selected,
      child: visual,
    );
  }
}
