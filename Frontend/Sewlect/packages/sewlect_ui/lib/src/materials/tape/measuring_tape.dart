import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/foundations/tokens/sewlect_colors.dart';
import 'package:sewlect_ui/src/foundations/tokens/tape_spec.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';
import 'package:sewlect_ui/src/materials/outline/surface_outline.dart';
import 'package:sewlect_ui/src/materials/surface/outline_shadow_painter.dart';
import 'package:sewlect_ui/src/materials/surface/outline_surface_painter.dart';

class MeasuringTape extends StatelessWidget {
  const new({
    this.axis = Axis.horizontal,
    this.startLabel,
    this.endLabel,
    this.fill,
    super.key,
  });

  final Axis axis;
  final String? startLabel;
  final String? endLabel;

  /// Painted on the tape and under its ticks, so they stay readable.
  final Widget? fill;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final tape = theme.tape;
    final colors = theme.colors;
    final outline = RoundedRectOutline(tape.radius);
    final horizontal = axis == Axis.horizontal;
    final style = theme.text.tapeNumerals;

    Widget label(String text, {required bool start}) {
      final content = Text(text, style: style, maxLines: 1);
      if (horizontal) {
        return Positioned(
          left: start ? tape.labelInset : null,
          right: start ? null : tape.labelInset,
          bottom: tape.labelEdgeInset,
          child: content,
        );
      }
      return Positioned(
        left: tape.labelEdgeInset,
        top: start ? tape.labelInset : null,
        bottom: start ? null : tape.labelInset,
        child: RotatedBox(quarterTurns: 3, child: content),
      );
    }

    return CustomPaint(
      painter: OutlineShadowPainter(
        outline: outline,
        shadows: [theme.shadows.tape],
      ),
      child: CustomPaint(
        painter: OutlineSurfacePainter(
          outline: outline,
          gradient: LinearGradient(
            begin: horizontal ? Alignment.topCenter : Alignment.centerLeft,
            end: horizontal ? Alignment.bottomCenter : Alignment.centerRight,
            colors: [
              colors.white.withValues(alpha: tape.fillOpacity),
              colors.ice.withValues(alpha: tape.fillOpacity),
            ],
          ),
          borderColor: colors.white,
          borderWidth: tape.borderWidth,
        ),
        foregroundPainter: _TicksPainter(
          axis: axis,
          outline: outline,
          colors: colors,
          spec: tape,
        ),
        child: SizedBox(
          width: horizontal ? double.infinity : tape.thickness,
          height: horizontal ? tape.thickness : double.infinity,
          child: Stack(
            children: [
              if (fill case final fill?)
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(tape.radius),
                    child: fill,
                  ),
                ),
              if (startLabel case final text?) label(text, start: true),
              if (endLabel case final text?) label(text, start: false),
            ],
          ),
        ),
      ),
    );
  }
}

class _TicksPainter extends CustomPainter {
  const new({
    required this.axis,
    required this.outline,
    required this.colors,
    required this.spec,
  });

  final Axis axis;
  final SurfaceOutline outline;
  final SewlectColors colors;
  final TapeSpec spec;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas
      ..save()
      ..clipPath(outline.insetPath(rect, spec.borderWidth));
    _ticks(
      canvas,
      size,
      spacing: spec.minorSpacing,
      thickness: spec.minorWidth,
      length: spec.minorLength,
      color: colors.azure.withValues(alpha: spec.minorOpacity),
    );
    _ticks(
      canvas,
      size,
      spacing: spec.majorSpacing,
      thickness: spec.majorWidth,
      length: spec.majorLength,
      color: colors.deepBlue.withValues(alpha: spec.majorOpacity),
    );
    canvas.restore();
  }

  void _ticks(
    Canvas canvas,
    Size size, {
    required double spacing,
    required double thickness,
    required double length,
    required Color color,
  }) {
    final paint = Paint()..color = color;
    final horizontal = axis == Axis.horizontal;
    final extent = horizontal ? size.width : size.height;
    final origin = spec.borderWidth;
    for (var position = origin; position < extent; position += spacing) {
      canvas.drawRect(
        horizontal
            ? Rect.fromLTWH(position, origin, thickness, length)
            : Rect.fromLTWH(
                size.width - origin - length,
                position,
                length,
                thickness,
              ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_TicksPainter oldDelegate) => oldDelegate.axis != axis;
}
