import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';
import 'package:sewlect_ui/src/materials/outline/surface_outline.dart';
import 'package:sewlect_ui/src/materials/stitch/dashed_path_painter.dart';

class Stitched extends StatelessWidget {
  const new({
    required this.radius,
    required this.child,
    this.compact = false,
    this.fine = false,
    this.onGradient = false,
    this.color,
    this.progress = 1,
    super.key,
  });

  final double radius;
  final Widget child;
  final bool compact;
  final bool fine;
  final bool onGradient;
  final Color? color;
  final double progress;

  static DashedPathPainter painter(
    BuildContext context, {
    required SurfaceOutline outline,
    bool compact = false,
    bool fine = false,
    bool onGradient = false,
    Color? color,
    double progress = 1,
  }) {
    final theme = context.sewlect;
    final stitch = theme.stitch;
    final inset = compact ? stitch.compactInset : stitch.inset;
    return DashedPathPainter(
      pathFor: (size) => outline.insetPath(Offset.zero & size, inset),
      color:
          color ??
          (onGradient
              ? theme.colors.white.withValues(alpha: stitch.onGradientOpacity)
              : theme.colors.seam),
      strokeWidth: fine ? stitch.fineWidth : stitch.width,
      dash: stitch.dash,
      gap: stitch.gap,
      progress: progress,
    );
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: painter(
        context,
        outline: RoundedRectOutline(radius),
        compact: compact,
        fine: fine,
        onGradient: onGradient,
        color: color,
        progress: progress,
      ),
      child: child,
    );
  }
}
