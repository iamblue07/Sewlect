import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/profile/presentation/widgets/season_toggle_chip.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

/// The profile's "Match the current season" row: the title and what it does on
/// the left, the same switch as in the feed header on the right.
class SeasonRow extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.profile;
    final l10n = context.l10n;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: spec.rowMinHeight),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: spec.rowVerticalPadding),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.profileSeasonTitle, style: theme.text.labelMuted),
                  SizedBox(height: spec.rowValueGap),
                  Text(l10n.profileSeasonNote, style: theme.text.labelMuted),
                ],
              ),
            ),
            SizedBox(width: theme.spacing.s12),
            const SeasonToggleChip(),
          ],
        ),
      ),
    );
  }
}
