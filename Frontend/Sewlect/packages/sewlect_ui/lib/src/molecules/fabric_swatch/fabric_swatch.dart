import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/stitch/dashed_path_painter.dart';

class FabricSwatch extends StatelessWidget {
  const new({required this.label, this.color, super.key});

  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.look;
    final stitch = theme.stitch;
    final color = this.color;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: CustomPaint(
            size: Size.square(spec.swatchSize),
            painter: _PinkedPainter(
              fill: color ?? theme.colors.white,
              edge: theme.colors.seam,
              edgeWidth: spec.swatchEdgeWidth,
              tooth: spec.swatchTooth,
            ),
            foregroundPainter: color != null
                ? null
                : DashedPathPainter(
                    pathFor: (size) =>
                        Path()
                          ..addRect((Offset.zero & size).deflate(stitch.inset)),
                    color: theme.colors.azure,
                    strokeWidth: stitch.fineWidth,
                    dash: stitch.dash / 2,
                    gap: stitch.gap / 2,
                  ),
          ),
        ),
        SizedBox(width: theme.spacing.s4),
        Flexible(
          child: Text(
            label,
            style: theme.text.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _PinkedPainter extends CustomPainter {
  const new({
    required this.fill,
    required this.edge,
    required this.edgeWidth,
    required this.tooth,
  });

  final Color fill;
  final Color edge;
  final double edgeWidth;
  final double tooth;

  @override
  void paint(Canvas canvas, Size size) {
    final path = _pinked(size);
    canvas
      ..drawPath(path, Paint()..color = fill)
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = edgeWidth
          ..color = edge,
      );
  }

  Path _pinked(Size size) {
    final inner = tooth / 2;
    final corners = [
      Offset.zero,
      Offset(size.width, 0),
      Offset(size.width, size.height),
      Offset(0, size.height),
    ];
    final path = Path()..moveTo(0, 0);
    for (var side = 0; side < corners.length; side++) {
      final from = corners[side];
      final to = corners[(side + 1) % corners.length];
      final along = to - from;
      final length = along.distance;
      final teeth = (length / tooth).floor();
      final direction = along / length;
      final inward = Offset(-direction.dy, direction.dx);
      for (var index = 0; index < teeth; index++) {
        final step = length / teeth;
        final peak = from + direction * (step * (index + 0.5)) + inward * inner;
        final end = from + direction * (step * (index + 1));
        path
          ..lineTo(peak.dx, peak.dy)
          ..lineTo(end.dx, end.dy);
      }
    }
    return path..close();
  }

  @override
  bool shouldRepaint(_PinkedPainter oldDelegate) =>
      oldDelegate.fill != fill || oldDelegate.edge != edge;
}
