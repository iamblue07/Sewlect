import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class FeedSearchSummary extends StatelessWidget {
  const new({
    required this.count,
    required this.forSomeoneElse,
    required this.fallback,
    super.key,
  });

  final int count;
  final bool forSomeoneElse;
  final bool fallback;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: spacing.s8,
          runSpacing: spacing.s4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.feedSearchOutfitCount(count),
                style: theme.text.title,
              ),
            ),
            Text(
              forSomeoneElse
                  ? l10n.feedSearchForSomeoneElse
                  : l10n.feedSearchForYou,
              style: theme.text.labelStrongMuted,
            ),
          ],
        ),
        if (fallback) ...[
          SizedBox(height: spacing.s4),
          Text(l10n.feedSearchFallback, style: theme.text.bodyMuted),
        ],
      ],
    );
  }
}
