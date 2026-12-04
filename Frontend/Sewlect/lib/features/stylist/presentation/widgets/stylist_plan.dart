import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/stylist/domain/enums/plan_standing.dart';
import 'package:sewlect/features/stylist/domain/models/proposal.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class StylistPlan extends StatelessWidget {
  const new({
    required this.proposal,
    required this.standing,
    required this.busy,
    required this.confirming,
    required this.onFindOutfits,
    required this.onKeepTalking,
    super.key,
  });

  final Proposal proposal;
  final PlanStanding standing;
  final bool busy;
  final bool confirming;
  final VoidCallback onFindOutfits;
  final VoidCallback onKeepTalking;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return switch (standing) {
      PlanStanding.current => PlanCard(
        overline: l10n.stylistPlanOverline,
        title: proposal.title,
        body: proposal.summary,
        primaryLabel: l10n.stylistFindOutfits,
        onPrimary: busy ? null : onFindOutfits,
        secondaryLabel: l10n.stylistKeepTalking,
        onSecondary: busy ? null : onKeepTalking,
        busy: confirming,
        busyLabel: l10n.stylistConfirming,
      ),
      PlanStanding.confirmed => PlanCard.confirmed(
        overline: l10n.stylistPlanOverline,
        title: proposal.title,
        body: proposal.summary,
        markLabel: l10n.stylistPlanConfirmed,
      ),
      PlanStanding.replaced => PlanCard.superseded(
        overline: l10n.stylistPlanOverline,
        title: proposal.title,
        body: proposal.summary,
        note: l10n.stylistPlanReplaced,
      ),
      PlanStanding.outdated => PlanCard.superseded(
        overline: l10n.stylistPlanOverline,
        title: proposal.title,
        body: proposal.summary,
        note: l10n.stylistPlanOutdated,
      ),
    };
  }
}
