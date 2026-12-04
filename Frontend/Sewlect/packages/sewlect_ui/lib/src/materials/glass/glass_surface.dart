import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/glass/glass_tier.dart';
import 'package:sewlect_ui/src/materials/outline/outline_clipper.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';
import 'package:sewlect_ui/src/materials/outline/surface_outline.dart';
import 'package:sewlect_ui/src/materials/stitch/stitched.dart';
import 'package:sewlect_ui/src/materials/surface/outline_shadow_painter.dart';
import 'package:sewlect_ui/src/materials/surface/outline_surface_painter.dart';

class GlassSurface extends StatelessWidget {
  const new({
    required this.child,
    this.tier = GlassTier.resting,
    this.radius,
    this.outline,
    this.stitched = true,
    this.compactStitch = false,
    this.stitchColor,
    this.padding,
    super.key,
  });

  final Widget child;
  final GlassTier tier;
  final double? radius;
  final SurfaceOutline? outline;
  final bool stitched;
  final bool compactStitch;
  final Color? stitchColor;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final glass = theme.glass;
    final outline =
        this.outline ?? RoundedRectOutline(radius ?? theme.radii.card);
    final blurred = tier == GlassTier.floating && theme.blurEnabled;
    final fillOpacity = switch (tier) {
      GlassTier.floating when blurred => glass.floatingFillOpacity,
      GlassTier.floating => glass.fallbackFillOpacity,
      GlassTier.resting => glass.restingFillOpacity,
    };

    Widget surface = CustomPaint(
      painter: OutlineSurfacePainter(
        outline: outline,
        color: theme.colors.white.withValues(alpha: fillOpacity),
        borderColor: theme.colors.white,
        borderWidth: glass.borderWidth,
        insetShadows: [theme.shadows.glassHighlight],
      ),
      foregroundPainter: stitched
          ? Stitched.painter(
              context,
              outline: outline,
              compact: compactStitch,
              color: stitchColor,
            )
          : null,
      child: switch (padding) {
        final padding? => Padding(padding: padding, child: child),
        null => child,
      },
    );

    if (blurred) {
      surface = ClipPath(
        clipper: OutlineClipper(outline),
        child: BackdropFilter.grouped(
          filter: glass.floatingFilter,
          child: surface,
        ),
      );
    }

    return CustomPaint(
      painter: OutlineShadowPainter(
        outline: outline,
        shadows: [
          if (blurred) theme.shadows.floating else theme.shadows.resting,
        ],
      ),
      child: surface,
    );
  }
}
