import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class FeedHeader extends StatelessWidget {
  const new({this.showTitle = true, this.accountAction, super.key});

  final bool showTitle;

  /// The person's small avatar, given by the app so the feed doesn't depend on
  /// the profile feature.
  final Widget? accountAction;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        spacing.screenGutter,
        spacing.s8,
        spacing.screenGutter,
        0,
      ),
      child: Row(
        children: [
          SewlectMark(size: theme.brand.headerMarkSize),
          SizedBox(width: spacing.s8),
          SewlectWordmark(size: theme.brand.headerWordmarkSize),
          const Spacer(),
          if (showTitle)
            Semantics(
              header: true,
              child: Text(context.l10n.feedTitle, style: theme.text.titleSmall),
            ),
          if (accountAction case final action?) ...[
            SizedBox(width: spacing.s12),
            action,
          ],
        ],
      ),
    );
  }
}
