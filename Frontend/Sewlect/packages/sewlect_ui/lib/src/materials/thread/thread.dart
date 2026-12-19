import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_theme.dart';
import 'package:sewlect_ui/src/materials/stitch/dashed_path.dart';
import 'package:sewlect_ui/src/materials/thread/rope_chain.dart';
import 'package:sewlect_ui/src/materials/thread/thread_style.dart';

class Thread extends StatelessWidget {
  const new({
    required this.from,
    required this.to,
    this.style = ThreadStyle.tag,
    this.fromControl,
    this.toControl,
    super.key,
  }) : chain = null;

  /// A thread drawn from a [RopeChain], which it follows as it moves.
  const new rope({required RopeChain this.chain, super.key})
    : from = Offset.zero,
      to = Offset.zero,
      style = ThreadStyle.tag,
      fromControl = null,
      toControl = null;

  final Offset from;
  final Offset to;
  final ThreadStyle style;
  final Offset? fromControl;
  final Offset? toControl;
  final RopeChain? chain;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final tag = style == ThreadStyle.tag;
    return SizedBox.expand(
      child: CustomPaint(
        painter: _ThreadPainter(
          theme: theme,
          style: style,
          from: from,
          to: to,
          fromControl:
              fromControl ?? (tag ? theme.thread.tagFromControl : Offset.zero),
          toControl:
              toControl ?? (tag ? theme.thread.tagToControl : Offset.zero),
          chain: chain,
        ),
      ),
    );
  }
}

class _ThreadPainter extends CustomPainter {
  const new({
    required this.theme,
    required this.style,
    required this.from,
    required this.to,
    required this.fromControl,
    required this.toControl,
    required this.chain,
  }) : super(repaint: chain);

  final SewlectTheme theme;
  final ThreadStyle style;
  final Offset from;
  final Offset to;
  final Offset fromControl;
  final Offset toControl;
  final RopeChain? chain;

  @override
  void paint(Canvas canvas, Size size) {
    final spec = theme.thread;
    final colors = theme.colors;
    final path =
        chain?.path() ??
        (Path()
          ..moveTo(from.dx, from.dy)
          ..cubicTo(
            from.dx + fromControl.dx,
            from.dy + fromControl.dy,
            to.dx + toControl.dx,
            to.dy + toControl.dy,
            to.dx,
            to.dy,
          ));

    switch (style) {
      case ThreadStyle.tag:
        canvas
          ..drawPath(
            path,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = spec.tagWidth
              ..strokeCap = StrokeCap.round
              ..color = colors.azure,
          )
          ..drawPath(
            dashedPath(path, dash: spec.tagDash, gap: spec.tagGap),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = spec.tagDashWidth
              ..color = colors.white.withValues(alpha: spec.tagDashOpacity),
          );
      case ThreadStyle.spine:
        canvas.drawPath(
          dashedPath(path, dash: theme.stitch.dash, gap: theme.stitch.gap),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = spec.spineWidth
            ..color = colors.azure.withValues(alpha: spec.spineOpacity),
        );
    }
  }

  @override
  bool shouldRepaint(_ThreadPainter oldDelegate) =>
      oldDelegate.style != style ||
      oldDelegate.from != from ||
      oldDelegate.to != to ||
      oldDelegate.fromControl != fromControl ||
      oldDelegate.toControl != toControl ||
      oldDelegate.chain != chain;
}
