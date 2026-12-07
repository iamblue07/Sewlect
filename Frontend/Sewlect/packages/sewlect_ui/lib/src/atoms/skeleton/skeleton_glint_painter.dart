import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_theme.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';
import 'package:sewlect_ui/src/materials/stitch/dashed_path.dart';

/// The inset stitch of a skeleton, with a glint that travels along it.
///
/// [glint] runs from 0 to 1 across the width. Without it (null, or under
/// reduced motion) the stitch is still.
class SkeletonGlintPainter extends CustomPainter {
  new({required this.theme, required this.radius, this.glint})
    : super(repaint: glint);

  final SewlectTheme theme;
  final double radius;
  final Animation<double>? glint;

  @override
  void paint(Canvas canvas, Size size) {
    final spec = theme.skeleton;
    final inset = spec.stitchInset;
    if (size.shortestSide < spec.minStitchSide) {
      return;
    }
    final path = dashedPath(
      RoundedRectOutline(radius).insetPath(Offset.zero & size, inset),
      dash: theme.stitch.dash,
      gap: theme.stitch.gap,
    );
    final color = theme.colors.azure;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = theme.stitch.fineWidth
      ..color = color.withValues(alpha: spec.stitchOpacity);
    canvas.drawPath(path, stroke);

    final progress = glint?.value;
    if (progress == null) {
      return;
    }
    // The glint is a bright band that crosses the stitch left to right.
    final band = size.width * spec.glintWidthFactor;
    final centre = -band + (size.width + 2 * band) * progress;
    final bright = color.withValues(alpha: spec.glintOpacity);
    final clear = color.withValues(alpha: 0);
    canvas.drawPath(
      path,
      stroke
        ..shader = LinearGradient(colors: [clear, bright, clear]).createShader(
          Rect.fromLTRB(centre - band / 2, 0, centre + band / 2, 0),
        ),
    );
  }

  @override
  bool shouldRepaint(SkeletonGlintPainter oldDelegate) =>
      oldDelegate.theme != theme ||
      oldDelegate.radius != radius ||
      oldDelegate.glint != glint;
}
