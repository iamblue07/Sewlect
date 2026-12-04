import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/stylist/presentation/widgets/stylist_summary.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class StylistResultsHeader extends StatelessWidget {
  const new({
    required this.title,
    required this.forSomeoneElse,
    required this.count,
    this.summary,
    super.key,
  });

  final String title;
  final bool forSomeoneElse;
  final int count;
  final String? summary;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final summary = this.summary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(title, style: theme.text.headline)),
        SizedBox(height: spacing.s8),
        Wrap(
          spacing: spacing.s8,
          runSpacing: spacing.s4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              forSomeoneElse ? l10n.stylistForSomeoneElse : l10n.stylistForYou,
              style: theme.text.labelStrong,
            ),
            Text(l10n.stylistOutfitCount(count), style: theme.text.labelMuted),
          ],
        ),
        if (summary != null) ...[
          SizedBox(height: spacing.s12),
          StylistSummary(text: summary),
        ],
      ],
    );
  }
}
