import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/atoms/button/sewlect_button.dart';
import 'package:sewlect_ui/src/atoms/button/sewlect_button_size.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon_name.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/glass/glass_surface.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';
import 'package:sewlect_ui/src/materials/stitch/stitch_seam.dart';
import 'package:sewlect_ui/src/materials/surface/outline_surface_painter.dart';

class PlanCard extends StatelessWidget {
  const new({
    required this.overline,
    required this.title,
    required this.body,
    required String this.primaryLabel,
    required this.onPrimary,
    required String this.secondaryLabel,
    required this.onSecondary,
    this.busy = false,
    this.busyLabel,
    super.key,
  }) : markLabel = null,
       note = null;

  const new confirmed({
    required this.overline,
    required this.title,
    required this.body,
    required String this.markLabel,
    super.key,
  }) : primaryLabel = null,
       onPrimary = null,
       secondaryLabel = null,
       onSecondary = null,
       busy = false,
       busyLabel = null,
       note = null;

  const new superseded({
    required this.overline,
    required this.title,
    required this.body,
    required String this.note,
    super.key,
  }) : primaryLabel = null,
       onPrimary = null,
       secondaryLabel = null,
       onSecondary = null,
       busy = false,
       busyLabel = null,
       markLabel = null;

  final String overline;
  final String title;
  final String body;
  final String? primaryLabel;
  final VoidCallback? onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final bool busy;
  final String? busyLabel;
  final String? markLabel;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.stylist;
    final colors = theme.colors;
    final text = theme.text;
    final outline = RoundedRectOutline(theme.radii.panel);
    final primaryLabel = this.primaryLabel;
    final secondaryLabel = this.secondaryLabel;
    final markLabel = this.markLabel;
    final note = this.note;

    final summary = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                overline,
                style: text.labelStrong.copyWith(color: colors.azure),
              ),
            ),
            if (markLabel != null) ...[
              SewlectIcon(
                SewlectIconName.check,
                size: spec.planMarkIconSize,
                color: colors.azure,
              ),
              SizedBox(width: theme.spacing.s4),
              Text(
                markLabel,
                style: text.labelStrong.copyWith(color: colors.deepBlue),
              ),
            ],
          ],
        ),
        SizedBox(height: spec.planGap),
        Semantics(header: true, child: Text(title, style: text.title)),
        SizedBox(height: spec.planSectionGap),
        const StitchSeam(),
        SizedBox(height: spec.planSectionGap),
        Text(body, style: text.body),
      ],
    );

    return CustomPaint(
      foregroundPainter: note == null
          ? OutlineSurfacePainter(
              outline: outline,
              color: colors.transparent,
              borderColor: colors.cyanLight,
              borderWidth: spec.planBorderWidth,
            )
          : null,
      child: GlassSurface(
        radius: theme.radii.panel,
        stitchColor: colors.cyanLight,
        padding: EdgeInsets.all(spec.planPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (note == null)
              summary
            else
              Opacity(opacity: spec.planSupersededOpacity, child: summary),
            if (note != null) ...[
              SizedBox(height: spec.planSectionGap),
              Text(note, style: text.labelMuted),
            ],
            if (primaryLabel != null && secondaryLabel != null) ...[
              SizedBox(height: spec.planSectionGap),
              Wrap(
                spacing: theme.spacing.s8,
                runSpacing: theme.spacing.s4,
                children: [
                  SewlectButton.primary(
                    label: primaryLabel,
                    onPressed: onPrimary,
                    size: SewlectButtonSize.compact,
                    busy: busy,
                    busyLabel: busyLabel,
                  ),
                  SewlectButton.secondary(
                    label: secondaryLabel,
                    onPressed: onSecondary,
                    size: SewlectButtonSize.compact,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
