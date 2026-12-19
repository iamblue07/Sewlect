import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

/// The feed's top: the brand and the person's avatar on one line, and, when
/// the app gives a season switch, the title with that switch on a line of
/// their own. The switch's label is a short sentence, so it is not squeezed
/// in beside the brand, where it would not fit a narrow phone or a large text.
class FeedHeader extends StatelessWidget {
  const new({
    this.showTitle = true,
    this.seasonAction,
    this.accountAction,
    super.key,
  });

  final bool showTitle;

  /// The season switch, given by the app like [accountAction] so the feed
  /// doesn't depend on the profile feature.
  final Widget? seasonAction;

  /// The person's small avatar, given by the app so the feed doesn't depend on
  /// the profile feature.
  final Widget? accountAction;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final seasonAction = this.seasonAction;
    // Without a switch the title stays on the brand line, beside the avatar.
    final titleBesideBrand = showTitle && seasonAction == null;

    Widget title() => Semantics(
      header: true,
      child: Text(
        context.l10n.feedTitle,
        style: theme.text.titleSmall,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        spacing.screenGutter,
        spacing.s8,
        spacing.screenGutter,
        0,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SewlectMark(size: theme.brand.headerMarkSize),
              SizedBox(width: spacing.s8),
              SewlectWordmark(size: theme.brand.headerWordmarkSize),
              const Spacer(),
              if (titleBesideBrand) title(),
              if (accountAction case final action?) ...[
                SizedBox(width: spacing.s12),
                action,
              ],
            ],
          ),
          if (seasonAction != null)
            Padding(
              padding: EdgeInsets.only(top: showTitle ? spacing.s8 : 0),
              child: Row(
                mainAxisAlignment: showTitle
                    ? MainAxisAlignment.spaceBetween
                    : MainAxisAlignment.end,
                children: [
                  if (showTitle) ...[
                    // The switch is the longer of the two, so it gets the room.
                    Flexible(child: title()),
                    SizedBox(width: spacing.s12),
                  ],
                  Flexible(flex: 3, child: seasonAction),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
