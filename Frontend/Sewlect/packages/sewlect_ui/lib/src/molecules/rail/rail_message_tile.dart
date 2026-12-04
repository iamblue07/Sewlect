import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';
import 'package:sewlect_ui/src/materials/stitch/dashed_path_painter.dart';

class RailMessageTile extends StatelessWidget {
  const new({required this.message, this.width, super.key});

  final String message;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.rail;
    final stitch = theme.stitch;
    final outline = RoundedRectOutline(spec.emptyRadius);

    return SizedBox(
      width: width ?? spec.pieceWidth * spec.messageWidthFactor,
      child: CustomPaint(
        foregroundPainter: DashedPathPainter(
          pathFor: (size) =>
              outline.insetPath(Offset.zero & size, stitch.fineWidth / 2),
          color: theme.colors.azure.withValues(alpha: theme.chip.edgeOpacity),
          strokeWidth: stitch.fineWidth,
          dash: stitch.dash,
          gap: stitch.gap,
        ),
        child: Padding(
          padding: EdgeInsets.all(spec.messagePadding),
          child: Center(
            child: Text(
              message,
              style: theme.text.labelMuted,
              textAlign: TextAlign.center,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }
}
