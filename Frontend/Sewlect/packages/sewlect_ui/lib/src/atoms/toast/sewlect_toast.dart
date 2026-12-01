import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/atoms/button/sewlect_button.dart';
import 'package:sewlect_ui/src/atoms/button/sewlect_button_size.dart';
import 'package:sewlect_ui/src/atoms/toast/sewlect_toast_action.dart';
import 'package:sewlect_ui/src/atoms/toast/sewlect_toast_tone.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/foundations/tokens/sewlect_duration.dart';
import 'package:sewlect_ui/src/materials/glass/glass_surface.dart';
import 'package:sewlect_ui/src/materials/glass/glass_tier.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';
import 'package:sewlect_ui/src/materials/surface/outline_surface_painter.dart';

class SewlectToast extends StatelessWidget {
  const new({
    required this.message,
    this.tone = SewlectToastTone.info,
    this.action,
    this.detail,
    this.detailAction,
    super.key,
  });

  final String message;
  final SewlectToastTone tone;
  final SewlectToastAction? action;
  final String? detail;
  final SewlectToastAction? detailAction;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.toast;
    final motion = context.sewlectMotion;
    final radius = theme.radii.tile;
    final detail = this.detail;

    final content = Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        spec.startPadding,
        spec.verticalPadding,
        spec.endPadding,
        spec.verticalPadding,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Line(text: message, style: theme.text.body, action: action),
          AnimatedSize(
            duration: motion.duration(SewlectDuration.medium),
            curve: motion.curve,
            alignment: AlignmentDirectional.topStart,
            child: detail == null
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: EdgeInsets.only(top: spec.detailGap),
                    child: _Line(
                      text: detail,
                      style: theme.text.labelMuted,
                      action: detailAction,
                    ),
                  ),
          ),
        ],
      ),
    );

    final surface = GlassSurface(
      tier: GlassTier.floating,
      radius: radius,
      compactStitch: true,
      child: content,
    );

    return switch (tone) {
      SewlectToastTone.info => surface,
      SewlectToastTone.error => CustomPaint(
        foregroundPainter: OutlineSurfacePainter(
          outline: RoundedRectOutline(radius),
          color: theme.colors.transparent,
          borderColor: theme.colors.azure,
          borderWidth: spec.errorBorderWidth,
        ),
        child: surface,
      ),
    };
  }
}

class _Line extends StatelessWidget {
  const new({required this.text, required this.style, required this.action});

  final String text;
  final TextStyle style;
  final SewlectToastAction? action;

  @override
  Widget build(BuildContext context) {
    final spec = context.sewlect.toast;
    final action = this.action;
    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              top: spec.textVerticalPadding,
              bottom: spec.textVerticalPadding,
              end: action == null ? spec.textEndInset : 0,
            ),
            child: Text(text, style: style),
          ),
        ),
        if (action != null)
          SewlectButton.text(
            label: action.label,
            size: SewlectButtonSize.compact,
            onPressed: action.onPressed,
          ),
      ],
    );
  }
}
