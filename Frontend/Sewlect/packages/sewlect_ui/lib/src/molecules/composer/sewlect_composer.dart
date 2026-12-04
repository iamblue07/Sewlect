import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/src/atoms/orb_button/sewlect_orb_button.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon_name.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/glass/glass_surface.dart';

class SewlectComposer extends StatelessWidget {
  const new({
    required this.controller,
    required this.hint,
    required this.fieldLabel,
    required this.sendLabel,
    required this.onSend,
    required this.maxLength,
    this.focusNode,
    this.busy = false,
    this.busyLabel,
    super.key,
  });

  final TextEditingController controller;
  final String hint;
  final String fieldLabel;
  final String sendLabel;
  final ValueChanged<String> onSend;
  final int maxLength;
  final FocusNode? focusNode;
  final bool busy;
  final String? busyLabel;

  bool _canSend(String value) {
    final length = value.trim().length;
    return !busy && length > 0 && length <= maxLength;
  }

  void _send() {
    final value = controller.text;
    if (_canSend(value)) {
      onSend(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.stylist;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: GlassSurface(
            radius: spec.composerRadius,
            compactStitch: true,
            padding: EdgeInsets.symmetric(
              horizontal: spec.composerHorizontalPadding,
              vertical: spec.composerVerticalPadding,
            ),
            child: Semantics(
              label: fieldLabel,
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                minLines: 1,
                maxLines: spec.composerMaxLines,
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.send,
                textCapitalization: TextCapitalization.sentences,
                inputFormatters: [LengthLimitingTextInputFormatter(maxLength)],
                onEditingComplete: _send,
                style: theme.text.bodyLarge,
                decoration: InputDecoration.collapsed(
                  hintText: hint,
                  hintStyle: theme.text.bodyLargeMuted,
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: spec.composerGap),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) => SewlectOrbButton(
            icon: SewlectIconName.send,
            semanticLabel: sendLabel,
            onPressed: busy || _canSend(value.text) ? _send : null,
            size: spec.composerOrbSize,
            iconSize: spec.composerSendIconSize,
            busy: busy,
            busyLabel: busyLabel,
          ),
        ),
      ],
    );
  }
}
