import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/foundations/tokens/light_field_spec.dart';
import 'package:sewlect_ui/src/foundations/tokens/sewlect_colors.dart';

class LightField extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: CustomPaint(
            painter: _LightFieldPainter(
              colors: theme.colors,
              spec: theme.lightField,
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _LightFieldPainter extends CustomPainter {
  const new({required this.colors, required this.spec});

  final SewlectColors colors;
  final LightFieldSpec spec;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(bounds, Paint()..color = colors.canvas);

    for (final pool in spec.pools) {
      final transform = Matrix4.identity()
        ..translateByDouble(
          pool.center.dx * size.width,
          pool.center.dy * size.height,
          0,
          1,
        )
        ..scaleByDouble(
          pool.radii.width * size.width,
          pool.radii.height * size.height,
          1,
          1,
        );
      canvas.drawRect(
        bounds,
        Paint()
          ..shader = ui.Gradient.radial(
            Offset.zero,
            1,
            [pool.color, pool.color.withValues(alpha: 0)],
            [0, spec.poolFadeStop],
            TileMode.clamp,
            transform.storage,
          ),
      );
    }

    final grid = Paint()
      ..color = colors.azure.withValues(alpha: spec.gridOpacity);
    for (var y = 0.0; y < size.height; y += spec.gridSpacing) {
      canvas.drawRect(
        Rect.fromLTWH(0, y, size.width, spec.gridLineWidth),
        grid,
      );
    }
    for (var x = 0.0; x < size.width; x += spec.gridSpacing) {
      canvas.drawRect(
        Rect.fromLTWH(x, 0, spec.gridLineWidth, size.height),
        grid,
      );
    }
  }

  @override
  bool shouldRepaint(_LightFieldPainter oldDelegate) => false;
}
