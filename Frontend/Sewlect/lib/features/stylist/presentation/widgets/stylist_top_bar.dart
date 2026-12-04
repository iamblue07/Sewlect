import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class StylistTopBar extends StatelessWidget {
  const new({required this.title, this.leading, this.trailing, super.key});

  final String title;
  final Widget? leading;
  final Widget? trailing;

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
          SizedBox(width: side, child: leading),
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
          SizedBox(width: side, child: trailing),
        ],
      ),
    );
  }
}
