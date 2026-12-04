import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/stitch/dashed_path_painter.dart';

class StitchSeam extends StatelessWidget {
  const new({this.width = double.infinity, super.key});

  final double width;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final stitch = theme.stitch;
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: stitch.width,
        child: CustomPaint(
          painter: DashedPathPainter(
            pathFor: (size) => Path()
              ..moveTo(0, size.height / 2)
              ..lineTo(size.width, size.height / 2),
            color: theme.colors.seam,
            strokeWidth: stitch.width,
            dash: stitch.dash,
            gap: stitch.gap,
          ),
        ),
      ),
    );
  }
}
