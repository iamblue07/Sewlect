import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/haptics/sewlect_haptic_feedback.dart';
import 'package:sewlect_ui/src/foundations/haptics/sewlect_haptics.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/foundations/tokens/sewlect_duration.dart';
import 'package:sewlect_ui/src/materials/outline/surface_outline.dart';

class SewlectPressable extends StatefulWidget {
  const new({
    required this.onPressed,
    required this.outline,
    required this.child,
    this.label,
    this.role,
    this.toggled,
    this.selected,
    this.haptic = SewlectHapticFeedback.none,
    this.busy = false,
    this.busyLabel,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  final VoidCallback? onPressed;
  final SurfaceOutline outline;
  final Widget child;
  final String? label;
  final SemanticsRole? role;
  final bool? toggled;
  final bool? selected;
  final SewlectHapticFeedback haptic;
  final bool busy;
  final String? busyLabel;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<SewlectPressable> createState() => _SewlectPressableState();
}

class _SewlectPressableState extends State<SewlectPressable> {
  bool _pressed = false;
  bool _focused = false;

  bool get _enabled => widget.onPressed != null;

  bool get _interactive => _enabled && !widget.busy;

  void _activate() {
    if (!_interactive) {
      return;
    }
    unawaited(SewlectHaptics.play(widget.haptic));
    widget.onPressed?.call();
  }

  void _setPressed(bool pressed) {
    if (_pressed != pressed) {
      setState(() => _pressed = pressed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final press = theme.press;
    final motion = context.sewlectMotion;
    final duration = motion.duration(SewlectDuration.short);
    final pressed = _pressed && _interactive;
    final dimmed = pressed || (widget.busy && motion.reduced);
    final opacity = switch ((_enabled, dimmed)) {
      (false, _) => press.disabledOpacity,
      (true, true) => press.pressedOpacity,
      (true, false) => 1.0,
    };

    final visual = CustomPaint(
      foregroundPainter: _focused && _enabled
          ? _FocusOutlinePainter(
              outline: widget.outline,
              color: theme.colors.azure,
              width: press.focusWidth,
              gap: press.focusGap,
            )
          : null,
      child: AnimatedScale(
        scale: pressed && !motion.reduced ? press.pressedScale : 1,
        duration: duration,
        curve: motion.curve,
        child: AnimatedOpacity(
          opacity: opacity,
          duration: duration,
          curve: motion.curve,
          child: widget.child,
        ),
      ),
    );

    return MergeSemantics(
      child: Semantics(
        container: true,
        button: widget.role == null,
        role: widget.role,
        enabled: _enabled,
        toggled: widget.toggled,
        selected: widget.selected,
        label: widget.label,
        value: widget.busy ? widget.busyLabel : null,
        liveRegion: widget.busy,
        onTap: _interactive ? _activate : null,
        child: FocusableActionDetector(
          enabled: _enabled,
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                _activate();
                return null;
              },
            ),
            ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
              onInvoke: (_) {
                _activate();
                return null;
              },
            ),
          },
          onShowFocusHighlight: (value) => setState(() => _focused = value),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTapDown: _interactive ? (_) => _setPressed(true) : null,
            onTapUp: _interactive ? (_) => _setPressed(false) : null,
            onTapCancel: () => _setPressed(false),
            onTap: _interactive ? _activate : null,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: press.minTouchTarget,
                minHeight: press.minTouchTarget,
              ),
              child: Center(widthFactor: 1, heightFactor: 1, child: visual),
            ),
          ),
        ),
      ),
    );
  }
}

class _FocusOutlinePainter extends CustomPainter {
  const new({
    required this.outline,
    required this.color,
    required this.width,
    required this.gap,
  });

  final SurfaceOutline outline;
  final Color color;
  final double width;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      outline.insetPath(Offset.zero & size, -(gap + width / 2)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_FocusOutlinePainter oldDelegate) =>
      oldDelegate.outline != outline ||
      oldDelegate.color != color ||
      oldDelegate.width != width ||
      oldDelegate.gap != gap;
}
