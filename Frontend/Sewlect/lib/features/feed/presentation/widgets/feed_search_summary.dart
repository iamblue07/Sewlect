import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/feed/domain/enums/relaxed_rule.dart';
import 'package:sewlect/l10n/app_localizations.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class FeedSearchSummary extends StatelessWidget {
  const new({
    required this.count,
    required this.forSomeoneElse,
    required this.fallback,
    this.relaxedRules = const {},
    super.key,
  });

  final int count;
  final bool forSomeoneElse;
  final bool fallback;

  /// The rules the search bent. It says so in a plain muted line: it is
  /// information, not a warning.
  final Set<RelaxedRule> relaxedRules;

  String? _relaxedNote(AppLocalizations l10n) {
    final warmth = relaxedRules.contains(RelaxedRule.warmth);
    final formality = relaxedRules.contains(RelaxedRule.formality);
    return switch ((warmth, formality)) {
      (true, true) => l10n.feedSearchRelaxedBoth,
      (true, false) => l10n.feedSearchRelaxedWarmth,
      (false, true) => l10n.feedSearchRelaxedFormality,
      (false, false) => null,
    };
  }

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
        if (_relaxedNote(l10n) case final note?) ...[
          SizedBox(height: spacing.s4),
          Text(note, style: theme.text.bodyMuted),
        ],
        if (fallback) ...[
          SizedBox(height: spacing.s4),
          Text(l10n.feedSearchFallback, style: theme.text.bodyMuted),
        ],
      ],
    );
  }
}
