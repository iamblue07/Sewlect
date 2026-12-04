import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/atoms/price/sewlect_price.dart';
import 'package:sewlect_ui/src/atoms/price/sewlect_price_size.dart';
import 'package:sewlect_ui/src/atoms/price/sewlect_price_tone.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/foundations/tokens/hang_tag_spec.dart';
import 'package:sewlect_ui/src/materials/surface/outline_shadow_painter.dart';
import 'package:sewlect_ui/src/materials/surface/outline_surface_painter.dart';
import 'package:sewlect_ui/src/molecules/hang_tag/horizontal_hang_tag_outline.dart';
import 'package:sewlect_ui/src/molecules/match_ring/match_ring.dart';

class HorizontalHangTag extends StatelessWidget {
  const new({required this.price, this.caption, this.percent, super.key});

  final num price;
  final String? caption;
  final int? percent;

  static const outline = HorizontalHangTagOutline();

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.hangTag;
    final percent = this.percent;
    final caption = this.caption;

    final content = Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        spec.horizontalStartPadding,
        spec.horizontalVerticalPadding,
        spec.horizontalEndPadding,
        spec.horizontalVerticalPadding,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SewlectPrice(
            price,
            size: SewlectPriceSize.large,
            tone: SewlectPriceTone.onGradient,
          ),
          if (percent != null || caption != null)
            SizedBox(width: spec.horizontalContentGap),
          if (percent != null) ...[
            MatchRing(percent: percent),
            SizedBox(width: spec.ringCaptionGap),
          ],
          if (caption != null)
            Flexible(
              child: Text(
                caption,
                style: theme.text.caption.copyWith(color: theme.colors.white),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
      ),
    );

    return CustomPaint(
      painter: OutlineShadowPainter(
        outline: outline,
        shadows: [theme.shadows.acrylic],
      ),
      child: CustomPaint(
        painter: OutlineSurfacePainter(
          outline: outline,
          gradient: theme.gradients.acrylic,
          insetShadows: [spec.highlight],
        ),
        foregroundPainter: _EyeletPainter(theme.hangTag, theme.colors.canvas),
        child: MergeSemantics(child: content),
      ),
    );
  }
}

class _EyeletPainter extends CustomPainter {
  const new(this.spec, this.hole);

  final HangTagSpec spec;
  final Color hole;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(
      spec.horizontalEyeletStart + spec.eyeletDiameter / 2,
      size.height / 2,
    );
    final core = spec.eyeletDiameter / 2;
    final halo = core + spec.eyeletHaloWidth;
    canvas
      ..drawCircle(
        center,
        halo + spec.eyeletRimWidth,
        Paint()..color = spec.eyeletRim,
      )
      ..drawCircle(center, halo, Paint()..color = spec.eyeletHalo)
      ..drawCircle(center, core, Paint()..color = hole);
  }

  @override
  bool shouldRepaint(_EyeletPainter oldDelegate) => false;
}
