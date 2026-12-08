import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/admin/domain/enums/audit_review_status.dart';
import 'package:sewlect/features/admin/domain/models/catalog_audit.dart';
import 'package:sewlect/features/admin/presentation/state/admin_labels.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

/// A decided audit: what was decided, and a way to take it back.
class ReviewedAuditTile extends StatelessWidget {
  const new({
    required this.audit,
    required this.acting,
    required this.onUndo,
    super.key,
  });

  final CatalogAudit audit;
  final bool acting;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final applied = audit.reviewStatus == AuditReviewStatus.applied;

    return SewlectSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  audit.product.name ?? l10n.adminAuditUnnamed,
                  style: theme.text.titleSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: spacing.s8),
              SewlectChip.display(
                label: l10n.reviewStatusLabel(audit.reviewStatus),
              ),
            ],
          ),
          if (applied)
            for (final change in audit.appliedChanges)
              Padding(
                padding: EdgeInsets.only(top: spacing.s4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.adminAuditChange(
                          change.before ?? l10n.adminAuditNotSet,
                          change.after ?? l10n.adminAuditNotSet,
                        ),
                        style: theme.text.labelMuted,
                      ),
                    ),
                    if (change.byHand)
                      Text(
                        l10n.adminAuditByHand,
                        style: theme.text.labelStrongMuted,
                      ),
                  ],
                ),
              ),
          SizedBox(height: spacing.s8),
          SewlectButton.secondary(
            label: applied ? l10n.adminAuditRevert : l10n.adminAuditReopen,
            size: SewlectButtonSize.compact,
            busy: acting,
            busyLabel: l10n.adminWorking,
            expand: true,
            onPressed: acting ? null : onUndo,
          ),
        ],
      ),
    );
  }
}
