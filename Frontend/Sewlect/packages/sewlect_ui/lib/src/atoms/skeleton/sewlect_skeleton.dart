import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/atoms/skeleton/skeleton_glint_painter.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/foundations/tokens/sewlect_duration.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';
import 'package:sewlect_ui/src/materials/surface/outline_surface_painter.dart';

enum _SkeletonShape { box, circle, text }

class SewlectSkeleton extends StatefulWidget {
  const new box({required this.height, this.width, this.radius, super.key})
    : style = null,
      lines = 1,
      _shape = _SkeletonShape.box;

  const new circle({required double size, super.key})
    : width = size,
      height = size,
      radius = null,
      style = null,
      lines = 1,
      _shape = _SkeletonShape.circle;

  const new text({required TextStyle this.style, this.lines = 1, super.key})
    : width = null,
      height = null,
      radius = null,
      _shape = _SkeletonShape.text;

  final double? width;
  final double? height;
  final double? radius;
  final TextStyle? style;
  final int lines;
  final _SkeletonShape _shape;

  @override
  State<SewlectSkeleton> createState() => _SewlectSkeletonState();
}

class _SewlectSkeletonState extends State<SewlectSkeleton>
    with TickerProviderStateMixin {
  /// How long the glint takes to cross the stitch.
  static const _glintDuration = Duration(milliseconds: 1600);

  late final AnimationController _controller = AnimationController(vsync: this);
  late final AnimationController _glint = AnimationController(
    vsync: this,
    duration: _glintDuration,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = context.sewlectMotion;
    if (motion.reduced) {
      _controller
        ..stop()
        ..value = 1;
      _glint
        ..stop()
        ..value = 0;
    } else {
      _controller.duration = motion.duration(SewlectDuration.pulse);
      if (!_controller.isAnimating) {
        _controller.repeat(reverse: true);
      }
      if (!_glint.isAnimating) {
        _glint.repeat();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _glint.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.skeleton;
    final opacity = _controller.drive(
      Tween<double>(begin: spec.dimOpacity, end: spec.brightOpacity),
    );
    return ExcludeSemantics(
      child: FadeTransition(opacity: opacity, child: _shape(context)),
    );
  }

  Widget _shape(BuildContext context) {
    final theme = context.sewlect;
    Widget block(double? width, double height, double radius) => SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: OutlineSurfacePainter(
          outline: RoundedRectOutline(radius),
          color: theme.colors.ice,
        ),
        foregroundPainter: SkeletonGlintPainter(
          theme: theme,
          radius: radius,
          glint: context.sewlectMotion.reduced ? null : _glint,
        ),
      ),
    );

    switch (widget._shape) {
      case _SkeletonShape.box:
        return block(
          widget.width,
          widget.height!,
          widget.radius ?? theme.radii.smallTile,
        );
      case _SkeletonShape.circle:
        return block(widget.width, widget.height!, theme.radii.pill);
      case _SkeletonShape.text:
        final style = widget.style!;
        final barHeight = MediaQuery.textScalerOf(context)
            .scale(style.fontSize ?? theme.text.body.fontSize!);
        final spec = theme.skeleton;
        return LayoutBuilder(
          builder: (context, constraints) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var line = 0; line < widget.lines; line++) ...[
                if (line > 0) SizedBox(height: spec.lineGap),
                block(
                  line == widget.lines - 1 && widget.lines > 1
                      ? constraints.maxWidth * spec.lastLineFactor
                      : constraints.maxWidth,
                  barHeight,
                  theme.radii.pill,
                ),
              ],
            ],
          ),
        );
    }
  }
}
