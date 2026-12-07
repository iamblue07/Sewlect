import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/haptics/sewlect_haptic_feedback.dart';
import 'package:sewlect_ui/src/foundations/haptics/sewlect_haptics.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/pin/pin.dart';
import 'package:sewlect_ui/src/materials/tape/measuring_tape.dart';

/// Pull-to-refresh as a measuring tape.
///
/// Pulling the list down past its top draws a tape out of the top edge with its
/// numerals counting. Past the tape spec's pull threshold a pin lands on the
/// tape; letting go then calls [onRefresh]. Letting go earlier does nothing.
///
/// The scrollable inside has to overscroll at the top (bouncing physics), since
/// the pull is read from its negative offset.
class SewlectPullToRefresh extends StatefulWidget {
  const new({
    required this.onRefresh,
    required this.child,
    this.enabled = true,
    super.key,
  });

  final VoidCallback onRefresh;
  final Widget child;

  /// When false the pull draws nothing and never refreshes.
  final bool enabled;

  @override
  State<SewlectPullToRefresh> createState() => _SewlectPullToRefreshState();
}

class _SewlectPullToRefreshState extends State<SewlectPullToRefresh> {
  final ValueNotifier<double> _pull = ValueNotifier(0);
  bool _dragging = false;

  @override
  void didUpdateWidget(SewlectPullToRefresh oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) {
      _pull.value = 0;
    }
  }

  @override
  void dispose() {
    _pull.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification notification) {
    if (!widget.enabled ||
        notification.depth != 0 ||
        notification.metrics.axis != Axis.vertical) {
      return false;
    }
    final spec = context.sewlect.tape;
    switch (notification) {
      case ScrollUpdateNotification(:final dragDetails) ||
          OverscrollNotification(:final dragDetails):
        // The first update without a finger is the release. Past the threshold
        // the pin has landed.
        if (_dragging && dragDetails == null) {
          _dragging = false;
          if (_pull.value >= spec.pullThreshold) {
            unawaited(SewlectHaptics.action(SewlectHapticAction.apply));
            widget.onRefresh();
          }
        }
        if (dragDetails != null) {
          _dragging = true;
        }
        final before = _pull.value;
        final pull = (-notification.metrics.pixels)
            .clamp(0, spec.pullMax)
            .toDouble();
        _pull.value = pull;
        if (before < spec.pullThreshold && pull >= spec.pullThreshold) {
          unawaited(SewlectHaptics.action(SewlectHapticAction.select));
        }
      case ScrollEndNotification():
        _dragging = false;
      default:
    }
    return false;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: Stack(
          fit: StackFit.expand,
          children: [
            widget.child,
            Positioned.fill(
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: ValueListenableBuilder<double>(
                    valueListenable: _pull,
                    builder: (context, pull, _) => PullTape(pull: pull),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
}

/// The tape drawn out of the top edge for a pull of [pull] pixels.
class PullTape extends StatelessWidget {
  const new({required this.pull, super.key});

  final double pull;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.tape;
    if (pull <= 0) {
      return const SizedBox.shrink();
    }
    final numeral = (pull / spec.pullStep).floor();
    final passed = pull >= spec.pullThreshold;
    return Align(
      alignment: Alignment.topCenter,
      child: SizedBox(
        height: pull,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            MeasuringTape(axis: Axis.vertical, endLabel: '$numeral'),
            if (passed)
              Positioned(bottom: -theme.pin.headSize / 2, child: const Pin()),
          ],
        ),
      ),
    );
  }
}
