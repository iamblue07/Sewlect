import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/haptics/sewlect_haptic_feedback.dart';
import 'package:sewlect_ui/src/foundations/haptics/sewlect_haptics.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/foundations/tokens/sewlect_duration.dart';
import 'package:sewlect_ui/src/materials/acrylic/acrylic_surface.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';
import 'package:sewlect_ui/src/materials/tape/measuring_tape.dart';

class SewlectTapeSlider extends StatefulWidget {
  const new({
    required this.stops,
    required this.index,
    required this.onChanged,
    required this.semanticLabel,
    required this.valueLabelOf,
    this.startLabel,
    this.endLabel,
    super.key,
  }) : assert(stops >= 2, 'A tape slider needs at least two stops.'),
       assert(index >= 0 && index < stops, 'The index must be a stop.');

  final int stops;
  final int index;
  final ValueChanged<int> onChanged;
  final String semanticLabel;
  final String Function(int index) valueLabelOf;
  final String? startLabel;
  final String? endLabel;

  @override
  State<SewlectTapeSlider> createState() => _SewlectTapeSliderState();
}

class _SewlectTapeSliderState extends State<SewlectTapeSlider> {
  int? _pending;
  bool _focused = false;

  int get _current => _pending ?? widget.index;

  @override
  void didUpdateWidget(SewlectTapeSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    _pending = null;
  }

  void _select(int index) {
    final target = index.clamp(0, widget.stops - 1);
    if (target == _current) {
      return;
    }
    _pending = target;
    unawaited(SewlectHaptics.action(SewlectHapticAction.select));
    widget.onChanged(target);
  }

  int _indexAt(double dx, double width, double inset) {
    final usable = math.max(width - inset * 2, 1);
    final fraction = ((dx - inset) / usable).clamp(0.0, 1.0);
    return (fraction * (widget.stops - 1)).round();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.tapeSlider;
    final colors = theme.colors;
    final motion = context.sewlectMotion;
    final duration = motion.duration(SewlectDuration.short);
    final height = math.max(spec.pullHeight, theme.press.minTouchTarget);
    final inset = spec.pullWidth / 2;
    final index = _current;
    final pullOutline = RoundedRectOutline(spec.pullRadius);
    final tapeRadius = Radius.circular(theme.tape.radius);

    return Semantics(
      slider: true,
      label: widget.semanticLabel,
      value: widget.valueLabelOf(index),
      increasedValue: index < widget.stops - 1
          ? widget.valueLabelOf(index + 1)
          : null,
      decreasedValue: index > 0 ? widget.valueLabelOf(index - 1) : null,
      onIncrease: index < widget.stops - 1 ? () => _select(index + 1) : null,
      onDecrease: index > 0 ? () => _select(index - 1) : null,
      child: FocusableActionDetector(
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.arrowRight): _StepIntent(1),
          SingleActivator(LogicalKeyboardKey.arrowUp): _StepIntent(1),
          SingleActivator(LogicalKeyboardKey.arrowLeft): _StepIntent(-1),
          SingleActivator(LogicalKeyboardKey.arrowDown): _StepIntent(-1),
        },
        actions: {
          _StepIntent: CallbackAction<_StepIntent>(
            onInvoke: (intent) {
              _select(_current + intent.delta);
              return null;
            },
          ),
        },
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        child: _Labelled(
          startLabel: widget.startLabel,
          endLabel: widget.endLabel,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final fraction = index / (widget.stops - 1);
              final center = inset + (width - inset * 2) * fraction;
              final trackTop = (height - spec.trackHeight) / 2;
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTapUp: (details) =>
                    _select(_indexAt(details.localPosition.dx, width, inset)),
                onHorizontalDragStart: (details) =>
                    _select(_indexAt(details.localPosition.dx, width, inset)),
                onHorizontalDragUpdate: (details) =>
                    _select(_indexAt(details.localPosition.dx, width, inset)),
                child: ExcludeSemantics(
                  child: SizedBox(
                    height: height,
                    width: width,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(
                          left: 0,
                          right: 0,
                          top: trackTop,
                          height: spec.trackHeight,
                          child: const MeasuringTape(),
                        ),
                        AnimatedPositioned(
                          duration: duration,
                          curve: motion.curve,
                          left: 0,
                          top: trackTop + spec.trackHeight - spec.fillHeight,
                          width: center,
                          height: spec.fillHeight,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: theme.gradients.progress,
                              borderRadius: BorderRadius.only(
                                bottomLeft: tapeRadius,
                              ),
                              boxShadow: [theme.shadows.progressGlow],
                            ),
                          ),
                        ),
                        AnimatedPositioned(
                          duration: duration,
                          curve: motion.curve,
                          left: center - inset,
                          top: (height - spec.pullHeight) / 2,
                          width: spec.pullWidth,
                          height: spec.pullHeight,
                          child: CustomPaint(
                            foregroundPainter: _focused
                                ? _FocusRingPainter(
                                    outline: pullOutline,
                                    color: colors.azure,
                                    width: theme.press.focusWidth,
                                    gap: theme.press.focusGap,
                                  )
                                : null,
                            child: AcrylicSurface(
                              outline: pullOutline,
                              child: Align(
                                alignment: Alignment.topCenter,
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    top: spec.pullDotInset,
                                  ),
                                  child: Container(
                                    width: spec.pullDotSize,
                                    height: spec.pullDotSize,
                                    decoration: BoxDecoration(
                                      color: colors.canvas,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Labelled extends StatelessWidget {
  const new({
    required this.startLabel,
    required this.endLabel,
    required this.child,
  });

  final String? startLabel;
  final String? endLabel;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final startLabel = this.startLabel;
    final endLabel = this.endLabel;
    if (startLabel == null && endLabel == null) {
      return child;
    }
    final style = context.sewlect.text.tapeNumerals;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        child,
        ExcludeSemantics(
          child: Row(
            children: [
              if (startLabel != null) Text(startLabel, style: style),
              const Spacer(),
              if (endLabel != null) Text(endLabel, style: style),
            ],
          ),
        ),
      ],
    );
  }
}

final class _StepIntent extends Intent {
  const new(this.delta);

  final int delta;
}

class _FocusRingPainter extends CustomPainter {
  const new({
    required this.outline,
    required this.color,
    required this.width,
    required this.gap,
  });

  final RoundedRectOutline outline;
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
  bool shouldRepaint(_FocusRingPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.width != width ||
      oldDelegate.gap != gap;
}
