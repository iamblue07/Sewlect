import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/foundations/tokens/sewlect_duration.dart';
import 'package:sewlect_ui/src/materials/pin/pin.dart';
import 'package:sewlect_ui/src/materials/tape/measuring_tape.dart';
import 'package:sewlect_ui/src/molecules/price_tape/price_tape_marker.dart';

class PriceTape extends StatelessWidget {
  const new({
    required this.segments,
    required this.startLabel,
    required this.endLabel,
    required this.semanticLabel,
    this.marker,
    super.key,
  });

  final List<double> segments;
  final PriceTapeMarker? marker;
  final String startLabel;
  final String endLabel;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.look;
    final tape = theme.tape;
    final marker = this.marker;
    final total = segments.fold<double>(0, (sum, value) => sum + value);
    final scale = math.max(total, marker?.value ?? 0);
    final filled = scale > 0 ? total / scale : 0.0;
    final zone = marker == null ? 0.0 : spec.tapeMarkerZone;
    final numerals = theme.text.tapeNumerals;
    final tints = [
      theme.colors.azure.withValues(alpha: spec.tapeSegmentOpacity),
      theme.colors.cyanLight.withValues(alpha: spec.tapeSegmentOpacity),
    ];

    return Semantics(
      container: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                return SizedBox(
                  height: zone + tape.thickness,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        top: zone,
                        child: const MeasuringTape(),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        top: zone,
                        height: tape.thickness,
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: context.sewlectMotion.duration(
                            SewlectDuration.long,
                          ),
                          curve: context.sewlectMotion.curve,
                          builder: (context, grow, _) => CustomPaint(
                            painter: _SegmentsPainter(
                              segments: segments,
                              scale: scale,
                              grow: grow,
                              tints: tints,
                              notchColor: theme.colors.white,
                              notchWidth: spec.tapeNotchWidth,
                              notchHeadWidth: spec.tapeNotchHeadWidth,
                              notchHeadDepth: spec.tapeNotchHeadDepth,
                              radius: tape.radius,
                            ),
                          ),
                        ),
                      ),
                      if (marker != null && scale > 0)
                        ..._marker(
                          context,
                          marker,
                          width,
                          marker.value / scale,
                        ),
                    ],
                  ),
                );
              },
            ),
            SizedBox(height: spec.tapeNumeralGap),
            Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: filled,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(startLabel, style: numerals, maxLines: 1),
                    Text(endLabel, style: numerals, maxLines: 1),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _marker(
    BuildContext context,
    PriceTapeMarker marker,
    double width,
    double fraction,
  ) {
    final theme = context.sewlect;
    final spec = theme.look;
    final head = theme.pin.headSize;
    final left = (width * fraction - head / 2).clamp(0.0, width - head);
    final flipped = fraction > spec.tapeMarkerFlipFraction;
    return [
      Positioned(
        left: flipped ? null : left + head + spec.tapeMarkerLabelGap,
        right: flipped ? width - left + spec.tapeMarkerLabelGap : null,
        top: 0,
        child: Text(marker.label, style: theme.text.tapeNumerals, maxLines: 1),
      ),
      Positioned(
        left: left,
        top: spec.tapeMarkerZone - head,
        child: const Pin(),
      ),
    ];
  }
}

class _SegmentsPainter extends CustomPainter {
  const new({
    required this.segments,
    required this.scale,
    required this.grow,
    required this.tints,
    required this.notchColor,
    required this.notchWidth,
    required this.notchHeadWidth,
    required this.notchHeadDepth,
    required this.radius,
  });

  final List<double> segments;
  final double scale;
  final double grow;
  final List<Color> tints;
  final Color notchColor;
  final double notchWidth;
  final double notchHeadWidth;
  final double notchHeadDepth;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    if (scale <= 0) {
      return;
    }
    canvas
      ..save()
      ..clipRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      );
    var start = 0.0;
    for (final (index, value) in segments.indexed) {
      final width = size.width * grow * value / scale;
      canvas.drawRect(
        Rect.fromLTWH(start, 0, width, size.height),
        Paint()..color = tints[index % tints.length],
      );
      if (index > 0) {
        final notch = Paint()..color = notchColor;
        canvas
          ..drawRect(
            Rect.fromLTWH(start - notchWidth / 2, 0, notchWidth, size.height),
            notch,
          )
          ..drawPath(
            Path()
              ..moveTo(start - notchHeadWidth / 2, 0)
              ..lineTo(start + notchHeadWidth / 2, 0)
              ..lineTo(start, notchHeadDepth)
              ..close(),
            notch,
          );
      }
      start += width;
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SegmentsPainter oldDelegate) =>
      oldDelegate.segments != segments ||
      oldDelegate.scale != scale ||
      oldDelegate.grow != grow;
}
