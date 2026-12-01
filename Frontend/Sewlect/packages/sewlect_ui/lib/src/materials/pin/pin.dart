import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_theme.dart';
import 'package:sewlect_ui/src/materials/surface/shadow_paint.dart';

class Pin extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    return SizedBox.square(
      dimension: theme.pin.headSize,
      child: CustomPaint(painter: _PinPainter(theme)),
    );
  }
}

class _PinPainter extends CustomPainter {
  const new(this.theme);

  final SewlectTheme theme;

  @override
  void paint(Canvas canvas, Size size) {
    final spec = theme.pin;
    final head = Offset.zero & size;
    final shadow = theme.shadows.pin;
    canvas
      ..drawOval(head.shift(shadow.offset), shadowPaint(shadow))
      ..drawOval(head, Paint()..shader = spec.head.createShader(head));

    final needle = Rect.fromLTWH(
      -spec.needleWidth / 2,
      0,
      spec.needleWidth,
      spec.needleLength,
    );
    canvas
      ..save()
      ..translate(
        spec.needleOrigin.dx + spec.needleWidth / 2,
        spec.needleOrigin.dy,
      )
      ..rotate(spec.needleAngle)
      ..drawRect(
        needle,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [spec.needleColor, spec.needleColor.withValues(alpha: 0)],
          ).createShader(needle),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_PinPainter oldDelegate) => false;
}
