import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/outline/surface_outline.dart';
import 'package:sewlect_ui/src/materials/stitch/stitched.dart';
import 'package:sewlect_ui/src/materials/surface/outline_shadow_painter.dart';
import 'package:sewlect_ui/src/materials/surface/outline_surface_painter.dart';

class AcrylicSurface extends StatelessWidget {
  const new({
    required this.outline,
    required this.child,
    this.padding,
    super.key,
  });

  final SurfaceOutline outline;
  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    return CustomPaint(
      painter: OutlineShadowPainter(
        outline: outline,
        shadows: [theme.shadows.acrylic],
      ),
      child: CustomPaint(
        painter: OutlineSurfacePainter(
          outline: outline,
          gradient: theme.gradients.acrylic,
        ),
        foregroundPainter: Stitched.painter(
          context,
          outline: outline,
          color: theme.colors.white.withValues(
            alpha: theme.acrylic.stitchOpacity,
          ),
        ),
        child: switch (padding) {
          final padding? => Padding(padding: padding, child: child),
          null => child,
        },
      ),
    );
  }
}
