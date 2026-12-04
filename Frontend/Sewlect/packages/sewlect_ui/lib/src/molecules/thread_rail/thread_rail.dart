import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/orb/shimmering_orb.dart';
import 'package:sewlect_ui/src/materials/stitch/dashed_path_painter.dart';
import 'package:sewlect_ui/src/molecules/thread_rail/thread_anchor.dart';

class ThreadRail extends StatelessWidget {
  const new({
    required this.child,
    this.anchor = ThreadAnchor.none,
    this.connectAbove = true,
    this.connectBelow = true,
    this.semanticLabel,
    super.key,
  });

  final Widget child;
  final ThreadAnchor anchor;
  final bool connectAbove;
  final bool connectBelow;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.stylist;
    final stitch = theme.stitch;
    final lineX = spec.threadOrbSize / 2;
    final orbCenter = spec.threadOrbTop + spec.threadOrbSize / 2;
    final label = semanticLabel;
    final thinking = anchor == ThreadAnchor.thinking;

    final rail = CustomPaint(
      painter: DashedPathPainter(
        pathFor: (size) {
          final from = connectAbove ? 0.0 : orbCenter;
          final to = connectBelow ? size.height : orbCenter;
          return Path()
            ..moveTo(lineX, from)
            ..lineTo(lineX, to);
        },
        color: theme.colors.azure.withValues(alpha: theme.thread.spineOpacity),
        strokeWidth: theme.thread.spineWidth,
        dash: stitch.dash,
        gap: stitch.gap,
      ),
      child: Stack(
        children: [
          if (anchor != ThreadAnchor.none)
            PositionedDirectional(
              start: 0,
              top: spec.threadOrbTop,
              child: ExcludeSemantics(
                child: ShimmeringOrb(
                  size: spec.threadOrbSize,
                  shimmering: thinking,
                ),
              ),
            ),
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: spec.threadGutter,
              bottom: spec.threadTurnGap,
            ),
            child: thinking
                ? ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: spec.threadOrbTop * 2 + spec.threadOrbSize,
                      minWidth: double.infinity,
                    ),
                    child: child,
                  )
                : child,
          ),
        ],
      ),
    );

    return label == null
        ? rail
        : Semantics(
            container: true,
            liveRegion: thinking,
            label: label,
            child: rail,
          );
  }
}
