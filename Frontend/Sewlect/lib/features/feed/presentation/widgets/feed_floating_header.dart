import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class FeedFloatingHeader extends StatefulWidget {
  const new({required this.pinned, required this.child, super.key});

  final bool pinned;
  final Widget child;

  @override
  State<FeedFloatingHeader> createState() => _FeedFloatingHeaderState();
}

class _FeedFloatingHeaderState extends State<FeedFloatingHeader>
    with SingleTickerProviderStateMixin {
  ScrollPosition? _position;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _position?.isScrollingNotifier.removeListener(_onScrollingChanged);
    _position = Scrollable.maybeOf(context)?.position;
    _position?.isScrollingNotifier.addListener(_onScrollingChanged);
  }

  @override
  void dispose() {
    _position?.isScrollingNotifier.removeListener(_onScrollingChanged);
    super.dispose();
  }

  void _onScrollingChanged() {
    final position = _position;
    final renderObject = context.findRenderObject();
    if (position == null || renderObject is! _RenderFeedFloatingHeader) {
      return;
    }
    if (position.isScrollingNotifier.value) {
      renderObject.stopSettling();
      return;
    }
    final direction = position.userScrollDirection;
    SchedulerBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted && !position.isScrollingNotifier.value) {
          renderObject.settle(direction);
        }
      })
      ..ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) {
    final motion = context.sewlectMotion;
    return _FloatingHeaderSliver(
      vsync: this,
      pinned: widget.pinned,
      slides: !motion.reduced,
      duration: motion.duration(SewlectDuration.medium),
      curve: motion.curve,
      child: widget.child,
    );
  }
}

class _FloatingHeaderSliver extends SingleChildRenderObjectWidget {
  const new({
    required this.vsync,
    required this.pinned,
    required this.slides,
    required this.duration,
    required this.curve,
    required Widget super.child,
  });

  final TickerProvider vsync;
  final bool pinned;
  final bool slides;
  final Duration duration;
  final Curve curve;

  @override
  _RenderFeedFloatingHeader createRenderObject(BuildContext context) =>
      _RenderFeedFloatingHeader(
        vsync: vsync,
        pinned: pinned,
        slides: slides,
        duration: duration,
        curve: curve,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderFeedFloatingHeader renderObject,
  ) {
    renderObject
      ..pinned = pinned
      ..slides = slides
      ..duration = duration
      ..curve = curve;
  }
}

class _RenderFeedFloatingHeader extends RenderSliverSingleBoxAdapter {
  new({
    required this.vsync,
    required this._pinned,
    required this.slides,
    required this.duration,
    required this.curve,
  });

  final TickerProvider vsync;
  bool slides;
  Duration duration;
  Curve curve;

  bool _pinned;
  double _hidden = 0;
  double? _lastScrollOffset;
  AnimationController? _settling;
  Animatable<double>? _slide;

  bool get pinned => _pinned;

  set pinned(bool value) {
    if (value == _pinned) {
      return;
    }
    _pinned = value;
    stopSettling();
    markNeedsLayout();
  }

  double get _extent => child?.size.height ?? 0;

  void stopSettling() {
    _settling?.stop();
  }

  void settle(ScrollDirection direction) {
    if (_pinned || !slides || direction == ScrollDirection.idle) {
      return;
    }
    if (_hidden <= 0 || _hidden >= _extent) {
      return;
    }
    final target = direction == ScrollDirection.reverse
        ? math.min(_extent, constraints.scrollOffset)
        : 0.0;
    if (target == _hidden) {
      return;
    }
    _slide = Tween<double>(
      begin: _hidden,
      end: target,
    ).chain(CurveTween(curve: curve));
    (_settling ??= (AnimationController(vsync: vsync)
        ..addListener(_onSettleTick)))
      ..duration = duration
      ..forward(from: 0);
  }

  void _onSettleTick() {
    final slide = _slide;
    final controller = _settling;
    if (slide != null && controller != null) {
      _hidden = slide.evaluate(controller);
      markNeedsLayout();
    }
  }

  @override
  void detach() {
    _settling?.dispose();
    _settling = null;
    super.detach();
  }

  @override
  void performLayout() {
    child!.layout(constraints.asBoxConstraints(), parentUsesSize: true);
    final extent = _extent;
    final offset = constraints.scrollOffset;
    final delta = offset - (_lastScrollOffset ?? 0);
    _lastScrollOffset = offset;

    if (_pinned) {
      _hidden = 0;
    } else if (slides) {
      _hidden += delta;
    } else if (delta < 0) {
      _hidden = 0;
    } else if (delta > 0 && offset > extent) {
      _hidden = extent;
    }
    _hidden = clampDouble(_hidden, 0, math.max(0, math.min(extent, offset)));

    final paintExtent = clampDouble(
      extent - _hidden,
      0,
      constraints.remainingPaintExtent,
    );
    geometry = SliverGeometry(
      scrollExtent: extent,
      paintOrigin: math.min(constraints.overlap, 0),
      paintExtent: paintExtent,
      layoutExtent: clampDouble(extent - offset, 0, paintExtent),
      maxPaintExtent: extent,
      hasVisualOverflow: true,
    );
  }

  @override
  double childMainAxisPosition(RenderBox child) => -_hidden;

  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) {
    transform.translateByDouble(0, -_hidden, 0, 1);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child case final child? when geometry!.visible) {
      context.paintChild(child, offset.translate(0, -_hidden));
    }
  }

  @override
  void showOnScreen({
    RenderObject? descendant,
    Rect? rect,
    Duration duration = Duration.zero,
    Curve curve = Curves.ease,
  }) {}
}
