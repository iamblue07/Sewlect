import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/atoms/orb_button/sewlect_orb_button.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon_name.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';

class RailSendButton extends StatelessWidget {
  const new({required this.semanticLabel, required this.onPressed, super.key});

  final String semanticLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final spec = context.sewlect.rail;

    return SewlectOrbButton(
      icon: SewlectIconName.send,
      semanticLabel: semanticLabel,
      onPressed: onPressed,
      size: spec.sendOrbSize,
      iconSize: spec.sendIconSize,
    );
  }
}
