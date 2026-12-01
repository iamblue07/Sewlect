import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class OnboardingBlock extends StatelessWidget {
  const new({
    required this.heading,
    required this.child,
    this.trailing,
    super.key,
  });

  final String heading;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final trailing = this.trailing;
    return Padding(
      padding: EdgeInsets.only(bottom: spacing.s12),
      child: GlassSurface(
        radius: theme.radii.panel,
        padding: EdgeInsets.all(spacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(heading, style: theme.text.labelStrong),
                  ),
                ),
                ?trailing,
              ],
            ),
            SizedBox(height: spacing.s8),
            child,
          ],
        ),
      ),
    );
  }
}
