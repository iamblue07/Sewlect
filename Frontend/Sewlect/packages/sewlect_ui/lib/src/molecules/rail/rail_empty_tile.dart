import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon_name.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';
import 'package:sewlect_ui/src/materials/stitch/dashed_path_painter.dart';

class RailEmptyTile extends StatelessWidget {
  const new({required this.icon, required this.label, this.width, super.key});

  final SewlectIconName icon;
  final String label;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.rail;
    final stitch = theme.stitch;
    final outline = RoundedRectOutline(spec.emptyRadius);

    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: SizedBox(
          width: width ?? spec.pieceWidth,
          child: CustomPaint(
            foregroundPainter: DashedPathPainter(
              pathFor: (size) =>
                  outline.insetPath(Offset.zero & size, stitch.fineWidth / 2),
              color: theme.colors.azure.withValues(
                alpha: theme.chip.edgeOpacity,
              ),
              strokeWidth: stitch.fineWidth,
              dash: stitch.dash,
              gap: stitch.gap,
            ),
            child: Center(
              child: SewlectIcon(
                icon,
                size: spec.emptyIconSize,
                color: theme.colors.muted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
