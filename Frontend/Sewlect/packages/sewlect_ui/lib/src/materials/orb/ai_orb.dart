import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';
import 'package:sewlect_ui/src/materials/surface/outline_shadow_painter.dart';
import 'package:sewlect_ui/src/materials/surface/outline_surface_painter.dart';

class AiOrb extends StatelessWidget {
  const new({required this.size, this.child, super.key});

  final double size;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final outline = RoundedRectOutline(theme.radii.pill);
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: OutlineShadowPainter(
          outline: outline,
          shadows: [theme.shadows.orbGlow],
        ),
        child: CustomPaint(
          painter: OutlineSurfacePainter(
            outline: outline,
            gradient: theme.gradients.orb,
            insetShadows: [theme.shadows.orbShade],
          ),
          child: switch (child) {
            final child? => Center(child: child),
            null => null,
          },
        ),
      ),
    );
  }
}
