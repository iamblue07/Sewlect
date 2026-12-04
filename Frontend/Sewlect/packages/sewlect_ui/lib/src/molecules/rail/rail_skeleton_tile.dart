import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/atoms/skeleton/sewlect_skeleton.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';
import 'package:sewlect_ui/src/materials/stitch/running_stitch.dart';

class RailSkeletonTile extends StatelessWidget {
  const new({this.width, this.busyLabel, super.key});

  final double? width;
  final String? busyLabel;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.rail;
    final stitch = theme.stitch;

    final tile = ExcludeSemantics(
      child: SizedBox(
        width: width ?? spec.pieceWidth,
        child: RunningStitch(
          outline: RoundedRectOutline(spec.emptyRadius),
          inset: stitch.fineWidth / 2,
          color: theme.colors.azure.withValues(alpha: theme.chip.edgeOpacity),
          strokeWidth: stitch.fineWidth,
          running: true,
          child: SewlectSkeleton.box(
            height: double.infinity,
            radius: spec.emptyRadius,
          ),
        ),
      ),
    );

    final label = busyLabel;
    if (label == null) {
      return tile;
    }
    return Semantics(label: label, liveRegion: true, child: tile);
  }
}
