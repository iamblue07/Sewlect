import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';
import 'package:sewlect_ui/src/materials/stitch/running_stitch.dart';
import 'package:sewlect_ui/src/materials/surface/outline_surface_painter.dart';

class ProgressTrack extends StatelessWidget {
  const new({this.running = false, super.key});

  final bool running;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.progress;
    final colors = theme.colors;
    final outline = RoundedRectOutline(spec.radius);
    return RunningStitch(
      outline: outline,
      inset: spec.edgeWidth / 2,
      color: colors.azure.withValues(alpha: spec.edgeOpacity),
      strokeWidth: spec.edgeWidth,
      running: running,
      child: CustomPaint(
        painter: OutlineSurfacePainter(
          outline: outline,
          color: colors.white.withValues(alpha: spec.remainingFillOpacity),
        ),
        child: SizedBox(height: spec.height, width: double.infinity),
      ),
    );
  }
}
