import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon_name.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';
import 'package:sewlect_ui/src/materials/pin/pin.dart';
import 'package:sewlect_ui/src/materials/stitch/dashed_path_painter.dart';
import 'package:sewlect_ui/src/materials/surface/outline_shadow_painter.dart';
import 'package:sewlect_ui/src/materials/surface/outline_surface_painter.dart';

/// A paper swatch pinned at a slight tilt with a role glyph on it. The empty
/// and error states sit on one.
class PinnedSwatch extends StatelessWidget {
  const new({required this.glyph, super.key});

  final SewlectIconName glyph;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.emptyState;
    final outline = RoundedRectOutline(theme.radii.smallTile);
    return ExcludeSemantics(
      child: Transform.rotate(
        angle: spec.swatchTilt,
        child: SizedBox(
          width: spec.swatchWidth,
          height: spec.swatchHeight,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: OutlineShadowPainter(
                    outline: outline,
                    shadows: [theme.shadows.soft],
                  ),
                  child: CustomPaint(
                    painter: OutlineSurfacePainter(
                      outline: outline,
                      color: theme.colors.white,
                      borderColor: theme.colors.mist,
                      borderWidth: theme.stitch.width,
                    ),
                    foregroundPainter: DashedPathPainter(
                      pathFor: (box) => outline.insetPath(
                        Offset.zero & box,
                        spec.swatchInset,
                      ),
                      color: theme.colors.azure.withValues(alpha: 0.35),
                      strokeWidth: theme.stitch.fineWidth,
                      dash: theme.stitch.dash,
                      gap: theme.stitch.gap,
                    ),
                  ),
                ),
              ),
              SewlectIcon(
                glyph,
                size: spec.swatchGlyphSize,
                color: theme.colors.azure,
              ),
              Positioned(top: -theme.pin.headSize / 2, child: const Pin()),
            ],
          ),
        ),
      ),
    );
  }
}
