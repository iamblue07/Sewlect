import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

final class FeedTagSway {
  final Set<HangTagController> _visible = {};

  int get visibleCount => _visible.length;

  void show(HangTagController tag) => _visible.add(tag);

  void hide(HangTagController tag) => _visible.remove(tag);

  void sway(double peakDegrees) {
    for (final tag in _visible.toList()) {
      tag.push(peakDegrees);
    }
  }

  static FeedTagSway? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_FeedTagSwayScope>()?.sway;
}

class FeedTagSwayScope extends StatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  State<FeedTagSwayScope> createState() => _FeedTagSwayScopeState();
}

class _FeedTagSwayScopeState extends State<FeedTagSwayScope> {
  final FeedTagSway _sway = FeedTagSway();
  double _peakVelocity = 0;
  Duration? _lastStamp;

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth != 0 || notification.metrics.axis != Axis.vertical) {
      return false;
    }
    switch (notification) {
      case ScrollStartNotification():
        _peakVelocity = 0;
        _lastStamp = SchedulerBinding.instance.currentSystemFrameTimeStamp;
      case ScrollUpdateNotification(:final scrollDelta?):
        _track(scrollDelta);
      case ScrollEndNotification():
        _release();
      case _:
    }
    return false;
  }

  void _track(double delta) {
    final now = SchedulerBinding.instance.currentSystemFrameTimeStamp;
    final last = _lastStamp;
    _lastStamp = now;
    if (last == null || now <= last) {
      return;
    }
    final velocity = delta / ((now - last).inMicroseconds / 1e6);
    if (velocity.abs() > _peakVelocity.abs()) {
      _peakVelocity = velocity;
    }
  }

  void _release() {
    final peak = _peakVelocity;
    _peakVelocity = 0;
    _lastStamp = null;
    final motion = context.sewlect.motion;
    if (peak.abs() < motion.tagSwayMinSpeed) {
      return;
    }
    final degrees = (peak.abs() * motion.tagSwayGain).clamp(
      0.0,
      motion.tagSwayCap,
    );
    _sway.sway(-peak.sign * degrees);
  }

  @override
  Widget build(BuildContext context) => _FeedTagSwayScope(
    sway: _sway,
    child: NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: widget.child,
    ),
  );
}

class _FeedTagSwayScope extends InheritedWidget {
  const new({required this.sway, required super.child});

  final FeedTagSway sway;

  @override
  bool updateShouldNotify(_FeedTagSwayScope oldWidget) => false;
}
