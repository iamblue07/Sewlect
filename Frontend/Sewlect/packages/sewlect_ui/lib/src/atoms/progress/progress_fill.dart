import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';
import 'package:sewlect_ui/src/materials/surface/outline_shadow_painter.dart';
import 'package:sewlect_ui/src/materials/surface/outline_surface_painter.dart';

class ProgressFill extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.progress;
    final outline = RoundedRectOutline(spec.radius);
    return CustomPaint(
      painter: OutlineShadowPainter(
        outline: outline,
        shadows: [theme.shadows.progressGlow],
      ),
      child: CustomPaint(
        painter: OutlineSurfacePainter(
          outline: outline,
          gradient: theme.gradients.progress,
        ),
        child: SizedBox(height: spec.height, width: double.infinity),
      ),
    );
  }
}
