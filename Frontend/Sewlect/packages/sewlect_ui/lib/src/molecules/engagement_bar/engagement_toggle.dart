import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/haptics/sewlect_haptic_feedback.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon_name.dart';
import 'package:sewlect_ui/src/foundations/interaction/sewlect_pressable.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';
import 'package:sewlect_ui/src/materials/pin/pin.dart';
import 'package:sewlect_ui/src/materials/stitch/dashed_path_painter.dart';

/// What the toggle does when it turns on.
enum EngagementFlourish {
  /// A running stitch closes once around the icon.
  stitchRing,

  /// A pin drops onto the icon and settles.
  pinDrop,
}

/// A like or save toggle. Turning it on plays [flourish] once; under reduced
/// motion it just shows the filled icon.
class EngagementToggle extends StatefulWidget {
  const new({
    required this.icon,
    required this.on,
    required this.action,
    required this.flourish,
    required this.label,
    required this.onPressed,
    this.count,
    this.countBelow = false,
    super.key,
  });

  final SewlectIconName icon;
  final bool on;
  final SewlectHapticAction action;
  final EngagementFlourish flourish;
  final String label;
  final int? count;
  final bool countBelow;
  final VoidCallback? onPressed;

  @override
  State<EngagementToggle> createState() => _EngagementToggleState();
}

class _EngagementToggleState extends State<EngagementToggle>
    with SingleTickerProviderStateMixin {
  /// How long the flourish takes, the ring closing and the pin settling.
  static const _duration = Duration(milliseconds: 650);

  late final AnimationController _play = AnimationController(
    vsync: this,
    duration: _duration,
  );

  @override
  void didUpdateWidget(EngagementToggle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.on && widget.on && !context.sewlectMotion.reduced) {
      _play.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _play.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final color = widget.on ? theme.colors.azure : theme.colors.ink;
    final count = widget.count;
    final size = theme.iconButton.plainIconSize;
    final icon = SewlectIcon(
      widget.icon,
      filled: widget.on,
      size: size,
      color: color,
    );
    return SewlectPressable(
      onPressed: widget.onPressed,
      outline: RoundedRectOutline(theme.radii.pill),
      label: widget.label,
      toggled: widget.on,
      haptic: widget.action.feedback,
      child: Flex(
        direction: widget.countBelow ? Axis.vertical : Axis.horizontal,
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: AnimatedBuilder(
              animation: _play,
              builder: (context, child) => switch (widget.flourish) {
                _ when !_play.isAnimating => child!,
                EngagementFlourish.stitchRing => CustomPaint(
                  foregroundPainter: DashedPathPainter(
                    pathFor: (box) => Path()
                      ..addOval(
                        Rect.fromCircle(
                          center: box.center(Offset.zero),
                          radius: size * 0.85,
                        ),
                      ),
                    color: theme.colors.azure.withValues(
                      alpha: 1 - _fade(_play.value),
                    ),
                    strokeWidth: theme.stitch.width,
                    dash: theme.stitch.dash,
                    gap: theme.stitch.gap,
                    progress: Curves.easeOut.transform(
                      math.min(1, _play.value / 0.7),
                    ),
                  ),
                  child: child,
                ),
                EngagementFlourish.pinDrop => Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    child!,
                    Positioned(
                      top: -theme.pin.headSize * 0.5,
                      child: IgnorePointer(
                        child: Opacity(
                          opacity: 1 - _fade(_play.value),
                          child: Transform.translate(
                            offset: Offset(0, -_dropHeight * (1 - _land())),
                            child: const Pin(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              },
              child: icon,
            ),
          ),
          if (count != null) ...[
            SizedBox.square(dimension: theme.iconButton.countGap),
            Text(
              '$count',
              style: theme.text.labelStrong.copyWith(color: color),
            ),
          ],
        ],
      ),
    );
  }

  static const _dropHeight = 14.0;

  /// The pin falls in the first half and settles with one small overshoot.
  double _land() =>
      Curves.easeOutBack.transform(math.min(1, _play.value / 0.55));

  /// Both flourishes fade out over the last quarter.
  double _fade(double t) => math.max(0, (t - 0.75) / 0.25);
}
