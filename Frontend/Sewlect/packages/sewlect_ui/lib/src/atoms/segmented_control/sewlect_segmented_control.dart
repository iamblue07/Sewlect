import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/haptics/sewlect_haptic_feedback.dart';
import 'package:sewlect_ui/src/foundations/interaction/sewlect_pressable.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/foundations/tokens/sewlect_duration.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';
import 'package:sewlect_ui/src/materials/surface/outline_shadow_painter.dart';
import 'package:sewlect_ui/src/materials/surface/outline_surface_painter.dart';

class SewlectSegmentedControl extends StatelessWidget {
  const new({
    required this.segments,
    required this.selectedIndex,
    required this.onChanged,
    super.key,
  }) : assert(segments.length >= 2, 'A segmented control needs two segments.');

  final List<String> segments;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.segmentedControl;
    final colors = theme.colors;
    final motion = context.sewlectMotion;
    final duration = motion.duration(SewlectDuration.medium);
    final style = theme.text.segment;
    final lineHeight = (TextPainter(
      text: TextSpan(text: segments.first, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout()).height;
    final segmentHeight = lineHeight + spec.segmentVerticalPadding * 2;
    final trackHeight = segmentHeight + spec.trackPadding * 2;
    final height = math.max(trackHeight, theme.press.minTouchTarget);
    final trackTop = (height - trackHeight) / 2;
    final trackOutline = RoundedRectOutline(theme.radii.chip);
    final thumbOutline = RoundedRectOutline(
      theme.radii.chip - spec.trackPadding,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final segmentWidth =
            (constraints.maxWidth - spec.trackPadding * 2) / segments.length;
        return Semantics(
          container: true,
          explicitChildNodes: true,
          role: SemanticsRole.tabBar,
          child: SizedBox(
            height: height,
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: trackTop,
                  height: trackHeight,
                  child: CustomPaint(
                    painter: OutlineSurfacePainter(
                      outline: trackOutline,
                      color: colors.white.withValues(
                        alpha: spec.trackFillOpacity,
                      ),
                      borderColor: colors.white,
                      borderWidth: spec.borderWidth,
                    ),
                  ),
                ),
                AnimatedPositioned(
                  duration: duration,
                  curve: motion.curve,
                  left: spec.trackPadding + segmentWidth * selectedIndex,
                  top: trackTop + spec.trackPadding,
                  width: segmentWidth,
                  height: segmentHeight,
                  child: CustomPaint(
                    painter: OutlineShadowPainter(
                      outline: thumbOutline,
                      shadows: [theme.shadows.thumb],
                    ),
                    child: CustomPaint(
                      painter: OutlineSurfacePainter(
                        outline: thumbOutline,
                        color: colors.white,
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  left: spec.trackPadding,
                  right: spec.trackPadding,
                  child: Row(
                    children: [
                      for (final (index, label) in segments.indexed)
                        Expanded(
                          child: SewlectPressable(
                            onPressed: () {
                              if (index != selectedIndex) {
                                onChanged(index);
                              }
                            },
                            outline: thumbOutline,
                            role: SemanticsRole.tab,
                            selected: index == selectedIndex,
                            haptic: index == selectedIndex
                                ? SewlectHapticFeedback.none
                                : SewlectHapticAction.select.feedback,
                            child: SizedBox(
                              width: segmentWidth,
                              height: segmentHeight,
                              child: Center(
                                child: AnimatedDefaultTextStyle(
                                  duration: duration,
                                  curve: motion.curve,
                                  style: style.copyWith(
                                    color: index == selectedIndex
                                        ? colors.azure
                                        : colors.muted,
                                  ),
                                  child: Text(
                                    label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
