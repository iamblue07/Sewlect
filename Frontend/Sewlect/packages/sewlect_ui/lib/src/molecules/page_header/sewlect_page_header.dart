import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/atoms/icon_button/sewlect_icon_button.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon_name.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';

class SewlectPageHeader extends StatelessWidget {
  const new({
    required this.title,
    required this.backLabel,
    required this.onBack,
    super.key,
  });

  final String title;
  final String backLabel;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final side = theme.iconButton.glassSize;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        spacing.screenGutter,
        spacing.s8,
        spacing.screenGutter,
        spacing.s4,
      ),
      child: Row(
        children: [
          SewlectIconButton.glass(
            icon: SewlectIconName.back,
            semanticLabel: backLabel,
            onPressed: onBack,
          ),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: theme.text.titleSmall,
                textAlign: TextAlign.center,
              ),
            ),
          ),
          SizedBox(width: side),
        ],
      ),
    );
  }
}
