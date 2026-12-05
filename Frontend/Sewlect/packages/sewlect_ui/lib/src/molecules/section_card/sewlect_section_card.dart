import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/glass/glass_surface.dart';

class SewlectSectionCard extends StatelessWidget {
  const new({
    required this.child,
    this.title,
    this.subtitle,
    this.trailing,
    super.key,
  });

  final Widget child;
  final String? title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.profile;
    final title = this.title;
    final subtitle = this.subtitle;

    return GlassSurface(
      radius: theme.radii.panel,
      padding: EdgeInsets.all(spec.cardPadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null || subtitle != null) ...[
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: spec.cardHeaderMinHeight),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (title != null)
                          Semantics(
                            header: true,
                            child: Text(title, style: theme.text.titleSmall),
                          ),
                        if (subtitle != null)
                          Text(subtitle, style: theme.text.labelMuted),
                      ],
                    ),
                  ),
                  ?trailing,
                ],
              ),
            ),
            SizedBox(height: theme.spacing.s8),
          ],
          child,
        ],
      ),
    );
  }
}
