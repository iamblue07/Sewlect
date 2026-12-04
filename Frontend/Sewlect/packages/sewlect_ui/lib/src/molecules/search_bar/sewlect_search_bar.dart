import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/src/atoms/icon_button/sewlect_icon_button.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon_name.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';
import 'package:sewlect_ui/src/materials/stitch/running_stitch.dart';
import 'package:sewlect_ui/src/materials/surface/outline_shadow_painter.dart';
import 'package:sewlect_ui/src/materials/surface/outline_surface_painter.dart';

class SewlectSearchBar extends StatelessWidget {
  const new({
    required this.controller,
    required this.focusNode,
    required this.hint,
    required this.fieldLabel,
    required this.onSubmit,
    required this.maxLength,
    this.resetLabel,
    this.onReset,
    this.busy = false,
    this.busyLabel,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;
  final String fieldLabel;
  final ValueChanged<String> onSubmit;
  final int maxLength;
  final String? resetLabel;
  final VoidCallback? onReset;
  final bool busy;
  final String? busyLabel;

  void _submit() {
    final value = controller.text;
    final length = value.trim().length;
    if (length > 0 && length <= maxLength) {
      onSubmit(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.search;
    final colors = theme.colors;
    final outline = RoundedRectOutline(theme.radii.pill);
    final onReset = this.onReset;
    final resetLabel = this.resetLabel;

    return ListenableBuilder(
      listenable: Listenable.merge([focusNode, controller]),
      builder: (context, _) {
        final focused = focusNode.hasFocus;
        final preview = !focused && controller.text.isNotEmpty;
        Widget glyph = ExcludeSemantics(
          child: SewlectIcon(
            SewlectIconName.search,
            size: spec.barIconSize,
            color: focused ? colors.azure : colors.muted,
          ),
        );
        if (busy && busyLabel != null) {
          glyph = Semantics(
            container: true,
            liveRegion: true,
            label: busyLabel,
            child: glyph,
          );
        }

        return CustomPaint(
          painter: OutlineShadowPainter(
            outline: outline,
            shadows: [theme.shadows.raised],
          ),
          child: RunningStitch(
            outline: outline,
            inset: theme.stitch.compactInset,
            color: focused || busy ? colors.azure : colors.seam,
            strokeWidth: theme.stitch.width,
            running: busy,
            child: CustomPaint(
              painter: OutlineSurfacePainter(
                outline: outline,
                color: colors.white.withValues(alpha: spec.barFillOpacity),
                borderColor: focused ? colors.azure : colors.white,
                borderWidth: spec.barBorderWidth,
              ),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: focusNode.requestFocus,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: spec.barHeight),
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: spec.barStartPadding,
                      end: spec.barEndPadding,
                    ),
                    child: Row(
                      children: [
                        glyph,
                        SizedBox(width: spec.barGap),
                        Expanded(
                          child: Stack(
                            alignment: AlignmentDirectional.centerStart,
                            children: [
                              Opacity(
                                opacity: preview ? 0 : 1,
                                alwaysIncludeSemantics: true,
                                child: Semantics(
                                  label: fieldLabel,
                                  inputType: SemanticsInputType.search,
                                  child: TextField(
                                    controller: controller,
                                    focusNode: focusNode,
                                    keyboardType: TextInputType.text,
                                    textInputAction: TextInputAction.search,
                                    inputFormatters: [
                                      LengthLimitingTextInputFormatter(
                                        maxLength,
                                      ),
                                    ],
                                    onEditingComplete: _submit,
                                    style: theme.text.bodyLarge,
                                    decoration: InputDecoration.collapsed(
                                      hintText: hint,
                                      hintStyle: theme.text.bodyLargeMuted
                                          .copyWith(
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                    ),
                                  ),
                                ),
                              ),
                              if (preview)
                                IgnorePointer(
                                  child: ExcludeSemantics(
                                    child: Text(
                                      controller.text,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.text.bodyLarge,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (onReset != null && resetLabel != null)
                          SewlectIconButton.plain(
                            icon: SewlectIconName.close,
                            semanticLabel: resetLabel,
                            onPressed: onReset,
                          )
                        else
                          SizedBox(width: spec.barGap),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
