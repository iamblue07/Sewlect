import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class LookPanel extends StatelessWidget {
  const new({
    required this.title,
    required this.child,
    this.trailing,
    super.key,
  });

  final String title;
  final String? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        spacing.screenGutter,
        spacing.s24,
        spacing.screenGutter,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing.s4),
            child: SewlectSectionHeader(title: title, trailing: trailing),
          ),
          SizedBox(height: spacing.s12),
          GlassSurface(
            radius: theme.radii.panel,
            padding: EdgeInsets.all(spacing.s16),
            child: child,
          ),
        ],
      ),
    );
  }
}
