import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/foundations/tokens/sewlect_duration.dart';

class RailMenuSlot extends StatelessWidget {
  const new({
    required this.open,
    required this.panelWidth,
    required this.bubble,
    required this.panel,
    this.instant = false,
    super.key,
  });

  final bool open;
  final double panelWidth;
  final Widget bubble;
  final Widget panel;
  final bool instant;

  @override
  Widget build(BuildContext context) {
    final spec = context.sewlect.rail;
    final motion = context.sewlectMotion;
    final duration = instant
        ? Duration.zero
        : motion.duration(SewlectDuration.medium);

    return TweenAnimationBuilder<double>(
      tween: Tween(end: open ? 1 : 0),
      duration: duration,
      curve: motion.curve,
      builder: (context, t, _) => SizedBox(
        width: lerpDouble(spec.bubbleWidth, panelWidth, t),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (t < 1)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: IgnorePointer(
                  ignoring: open,
                  child: Opacity(opacity: 1 - t, child: bubble),
                ),
              ),
            if (t > 0)
              ClipRect(
                child: OverflowBox(
                  alignment: AlignmentDirectional.centerStart,
                  minWidth: panelWidth,
                  maxWidth: panelWidth,
                  child: IgnorePointer(
                    ignoring: !open,
                    child: Opacity(opacity: t, child: panel),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
