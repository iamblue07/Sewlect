import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/foundations/tokens/sewlect_duration.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';
import 'package:sewlect_ui/src/materials/stitch/running_stitch.dart';
import 'package:sewlect_ui/src/materials/surface/outline_surface_painter.dart';
import 'package:sewlect_ui/src/materials/tape/measuring_tape.dart';

class TapeProgress extends StatelessWidget {
  const new({
    required this.value,
    required this.caption,
    required this.semanticLabel,
    this.holding = false,
    this.travel,
    super.key,
  });

  final double value;
  final String caption;
  final String semanticLabel;
  final bool holding;
  final Duration? travel;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.search;
    final colors = theme.colors;
    final motion = context.sewlectMotion;
    final outline = RoundedRectOutline(theme.tape.radius);

    final tape = RunningStitch(
      outline: outline,
      inset: -spec.tapeStitchOutset,
      color: holding ? colors.azure : colors.transparent,
      strokeWidth: theme.stitch.fineWidth,
      running: holding,
      child: Stack(
        children: [
          const MeasuringTape(),
          Positioned.fill(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: value.clamp(0, 1).toDouble()),
              duration: travel ?? spec.tapeTravel,
              curve: Curves.easeOutCubic,
              builder: (context, filled, _) => FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: filled,
                child: CustomPaint(
                  painter: OutlineSurfacePainter(
                    outline: outline,
                    color: colors.azure.withValues(alpha: spec.tapeFillOpacity),
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: SizedBox(
                      width: spec.tapeTipWidth,
                      height: double.infinity,
                      child: ColoredBox(color: colors.deepBlue),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    return Semantics(
      container: true,
      liveRegion: true,
      label: semanticLabel,
      value: caption,
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!motion.reduced) ...[
              tape,
              SizedBox(height: spec.tapeCaptionGap),
            ],
            AnimatedSwitcher(
              duration: motion.duration(SewlectDuration.medium),
              child: Text(
                caption,
                key: ValueKey(caption),
                style: theme.text.labelStrong,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
