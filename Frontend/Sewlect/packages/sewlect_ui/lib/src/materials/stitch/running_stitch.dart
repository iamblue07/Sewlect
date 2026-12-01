import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/foundations/tokens/sewlect_duration.dart';
import 'package:sewlect_ui/src/materials/outline/surface_outline.dart';
import 'package:sewlect_ui/src/materials/stitch/dashed_path_painter.dart';

class RunningStitch extends StatefulWidget {
  const new({
    required this.outline,
    required this.inset,
    required this.color,
    required this.strokeWidth,
    required this.running,
    required this.child,
    this.visible = true,
    super.key,
  });

  final SurfaceOutline outline;
  final double inset;
  final Color color;
  final double strokeWidth;
  final bool running;
  final bool visible;
  final Widget child;

  @override
  State<RunningStitch> createState() => _RunningStitchState();
}

class _RunningStitchState extends State<RunningStitch>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(RunningStitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final motion = context.sewlectMotion;
    if (widget.running && !motion.reduced) {
      _controller.duration = motion.duration(SewlectDuration.stitchRun);
      if (!_controller.isAnimating) {
        _controller.repeat();
      }
    } else {
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.visible && !widget.running) {
      return widget.child;
    }
    final stitch = context.sewlect.stitch;
    final period = stitch.dash + stitch.gap;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => CustomPaint(
        foregroundPainter: DashedPathPainter(
          pathFor: (size) =>
              widget.outline.insetPath(Offset.zero & size, widget.inset),
          color: widget.color,
          strokeWidth: widget.strokeWidth,
          dash: stitch.dash,
          gap: stitch.gap,
          phase: _controller.value * period,
        ),
        child: child,
      ),
      child: widget.child,
    );
  }
}
