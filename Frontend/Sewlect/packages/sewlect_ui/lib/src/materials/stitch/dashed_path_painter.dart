import 'package:flutter/rendering.dart';
import 'package:sewlect_ui/src/materials/stitch/dashed_path.dart';

typedef PathBuilder = Path Function(Size size);

class DashedPathPainter extends CustomPainter {
  const new({
    required this.pathFor,
    required this.color,
    required this.strokeWidth,
    required this.dash,
    required this.gap,
    this.progress = 1,
    this.phase = 0,
    this.strokeCap = StrokeCap.butt,
  });

  final PathBuilder pathFor;
  final Color color;
  final double strokeWidth;
  final double dash;
  final double gap;
  final double progress;
  final double phase;
  final StrokeCap strokeCap;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) {
      return;
    }
    canvas.drawPath(
      dashedPath(
        pathFor(size),
        dash: dash,
        gap: gap,
        progress: progress,
        phase: phase,
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = strokeCap
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(DashedPathPainter oldDelegate) =>
      oldDelegate.pathFor != pathFor ||
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.dash != dash ||
      oldDelegate.gap != gap ||
      oldDelegate.progress != progress ||
      oldDelegate.phase != phase ||
      oldDelegate.strokeCap != strokeCap;
}
