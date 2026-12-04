import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/haptics/sewlect_haptic_feedback.dart';
import 'package:sewlect_ui/src/foundations/interaction/sewlect_pressable.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';
import 'package:sewlect_ui/src/materials/surface/outline_surface_painter.dart';

class RailTile extends StatelessWidget {
  const new({
    required this.photo,
    required this.priceLabel,
    required this.semanticLabel,
    required this.onPressed,
    this.currentLabel,
    this.width,
    super.key,
  });

  final Widget photo;
  final String priceLabel;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final String? currentLabel;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.rail;
    final colors = theme.colors;
    final outline = RoundedRectOutline(spec.emptyRadius);
    final label = currentLabel;

    final picture = Stack(
      fit: StackFit.expand,
      children: [
        photo,
        if (label != null) ...[
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                foregroundPainter: OutlineSurfacePainter(
                  outline: outline,
                  color: colors.transparent,
                  borderColor: colors.azure,
                  borderWidth: spec.currentRingWidth,
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ColoredBox(
              color: colors.azure.withValues(alpha: spec.labelOpacity),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  vertical: spec.labelVerticalPadding,
                ),
                child: Text(
                  label,
                  style: theme.text.caption.copyWith(
                    color: colors.white,
                    fontSize: spec.currentLabelSize,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                ),
              ),
            ),
          ),
        ],
      ],
    );

    return SizedBox(
      width: width ?? spec.pieceWidth,
      child: SewlectPressable(
        onPressed: onPressed,
        outline: outline,
        label: semanticLabel,
        haptic: SewlectHapticFeedback.selection,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: picture),
            SizedBox(height: spec.priceGap),
            Text(
              priceLabel,
              style: theme.text.labelStrong,
              textAlign: TextAlign.center,
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }
}
