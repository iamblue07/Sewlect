import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/images/product_image_factory.dart';
import 'package:sewlect/core/l10n/join_parts.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/admin/domain/enums/audit_attribute.dart';
import 'package:sewlect/features/admin/domain/enums/audit_check.dart';
import 'package:sewlect/features/admin/domain/enums/audit_role.dart';
import 'package:sewlect/features/admin/domain/enums/audit_verdict.dart';
import 'package:sewlect/features/admin/domain/models/catalog_audit.dart';
import 'package:sewlect/features/admin/presentation/state/admin_labels.dart';
import 'package:sewlect/features/admin/presentation/state/audit_queue_state.dart';
import 'package:sewlect/features/admin/presentation/widgets/attribute_row.dart';
import 'package:sewlect/features/admin/presentation/widgets/score_gauge.dart';
import 'package:sewlect/l10n/app_localizations.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

/// An audit as an alteration ticket: the product, how sure the checks are, and
/// for each flagged attribute what it is now and what it could be.
class AuditCard extends ConsumerStatefulWidget {
  const new({
    required this.audit,
    required this.draft,
    required this.acting,
    required this.onToggle,
    required this.onPick,
    required this.onClear,
    required this.onChange,
    required this.onApply,
    required this.onRetire,
    required this.onDismiss,
    super.key,
  });

  final CatalogAudit audit;
  final AuditDraft draft;
  final bool acting;
  final ValueChanged<AuditAttribute> onToggle;
  final void Function(AuditAttribute attribute, String value) onPick;
  final ValueChanged<AuditAttribute> onClear;
  final ValueChanged<AuditAttribute> onChange;
  final VoidCallback onApply;
  final VoidCallback onRetire;
  final VoidCallback onDismiss;

  @override
  ConsumerState<AuditCard> createState() => _AuditCardState();
}

class _AuditCardState extends ConsumerState<AuditCard> {
  bool _expanded = false;
  bool _fineChecksOpen = false;

  @override
  void didUpdateWidget(AuditCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.audit.auditId != widget.audit.auditId) {
      _expanded = false;
      _fineChecksOpen = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final audit = widget.audit;
    final product = audit.product;
    final changes = widget.draft.changesFor(audit);
    final images = ref.watch(productImageFactoryProvider);
    final price = product.basePrice;
    final image = product.imageUrl;

    return SewlectSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: theme.admin.auditPhotoHeight,
            child: ProductPhoto(
              image: image == null ? null : images(image, product.productId),
              fit: ProductPhotoFit.contain,
              fallbackIcon: _roleIcon(product.role),
            ),
          ),
          SizedBox(height: spacing.s12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  product.name ?? l10n.adminAuditUnnamed,
                  style: theme.text.titleSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: spacing.s8),
              SewlectChip.display(label: l10n.verdictLabel(audit.verdict)),
            ],
          ),
          SizedBox(height: spacing.s4),
          Text(
            joinParts(l10n, [
              if (price != null)
                NumberFormat.simpleCurrency(
                  locale: l10n.localeName,
                  name: product.currency,
                ).format(price),
              if (product.role case final role?) l10n.roleLabel(role),
            ]),
            style: theme.text.labelMuted,
          ),
          if (product.description case final description?) ...[
            SizedBox(height: spacing.s8),
            Text(
              description,
              style: theme.text.body,
              maxLines: _expanded ? null : 3,
              overflow: _expanded
                  ? TextOverflow.visible
                  : TextOverflow.ellipsis,
            ),
            SewlectButton.text(
              label: _expanded
                  ? l10n.adminAuditDescriptionLess
                  : l10n.adminAuditDescriptionMore,
              size: SewlectButtonSize.compact,
              flush: true,
              onPressed: () => setState(() => _expanded = !_expanded),
            ),
          ],
          SizedBox(height: spacing.s12),
          Text(l10n.adminAuditChecks, style: theme.text.labelStrongMuted),
          SizedBox(height: spacing.s8),
          ..._checks(l10n),
          SizedBox(height: spacing.s8),
          ..._reason(l10n, theme.text.labelMuted),
          for (final attribute in audit.flaggedAttributes) ...[
            SizedBox(height: spacing.s8),
            AttributeRow(
              key: ValueKey('attribute-${attribute.name}'),
              audit: audit,
              attribute: attribute,
              draft: widget.draft,
              onToggle: () => widget.onToggle(attribute),
              onPick: (value) => widget.onPick(attribute, value),
              onClear: () => widget.onClear(attribute),
              onChange: () => widget.onChange(attribute),
            ),
          ],
          SizedBox(height: spacing.s16),
          ..._actions(l10n, changes.length),
        ],
      ),
    );
  }

  /// The checks under their threshold, then the rest behind a drop-down.
  List<Widget> _checks(AppLocalizations l10n) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final audit = widget.audit;
    final failed = <Widget>[];
    final fine = <Widget>[];
    for (final check in AuditCheck.values) {
      if (audit.scores[check] case final score?) {
        final threshold = audit.thresholds[check] ?? 0.5;
        (score < threshold ? failed : fine).add(
          Padding(
            padding: EdgeInsets.only(bottom: spacing.s4),
            child: ScoreGauge(
              label: l10n.checkLabel(check),
              value: score,
              threshold: threshold,
              valueLabel: _percent(l10n, score),
            ),
          ),
        );
      }
    }
    return [
      ...failed,
      if (fine.isNotEmpty)
        Semantics(
          button: true,
          expanded: _fineChecksOpen,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _fineChecksOpen = !_fineChecksOpen),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: spacing.s12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.adminAuditFineChecks(fine.length),
                      style: theme.text.labelMuted,
                    ),
                  ),
                  // The chevron points right as drawn.
                  RotatedBox(
                    quarterTurns: _fineChecksOpen ? 3 : 1,
                    child: SewlectIcon(
                      SewlectIconName.chev,
                      size: spacing.s16,
                      color: theme.colors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      if (_fineChecksOpen) ...fine,
    ];
  }

  List<Widget> _reason(AppLocalizations l10n, TextStyle style) {
    final audit = widget.audit;
    final text = switch (audit.verdict) {
      AuditVerdict.retire => l10n.adminAuditRetireWhy,
      AuditVerdict.review when audit.nameDoesNotMatch =>
        l10n.adminAuditReviewName,
      AuditVerdict.review => l10n.adminAuditReviewNoFix,
      _ => null,
    };
    return [if (text != null) Text(text, style: style)];
  }

  List<Widget> _actions(AppLocalizations l10n, int enabledChanges) {
    final spacing = context.sewlect.spacing;
    final audit = widget.audit;
    final busy = widget.acting;
    final canApply = enabledChanges > 0;
    return [
      if (canApply) ...[
        SewlectButton.primary(
          label: l10n.adminAuditApply(enabledChanges),
          hapticAction: SewlectHapticAction.apply,
          busy: busy,
          busyLabel: l10n.adminWorking,
          expand: true,
          onPressed: busy ? null : widget.onApply,
        ),
        SizedBox(height: spacing.s8),
      ],
      Row(
        children: [
          Expanded(
            child: audit.verdict == AuditVerdict.retire && !canApply
                ? SewlectButton.primary(
                    label: l10n.adminAuditRetire,
                    hapticAction: SewlectHapticAction.retire,
                    expand: true,
                    onPressed: busy ? null : widget.onRetire,
                  )
                : SewlectButton.secondary(
                    label: l10n.adminAuditRetire,
                    hapticAction: SewlectHapticAction.retire,
                    expand: true,
                    onPressed: busy ? null : widget.onRetire,
                  ),
          ),
          SizedBox(width: spacing.s8),
          Expanded(
            child: SewlectButton.secondary(
              label: l10n.adminAuditLooksFine,
              expand: true,
              onPressed: busy ? null : widget.onDismiss,
            ),
          ),
        ],
      ),
    ];
  }

  static SewlectIconName _roleIcon(AuditRole? role) => switch (role) {
    AuditRole.top => SewlectIconName.top,
    AuditRole.bottom => SewlectIconName.bottom,
    AuditRole.fullBody => SewlectIconName.fullBody,
    AuditRole.footwear => SewlectIconName.footwear,
    AuditRole.outerwear => SewlectIconName.outerwear,
    AuditRole.accessory => SewlectIconName.accessory,
    null => SewlectIconName.hanger,
  };

  static String _percent(AppLocalizations l10n, double value) =>
      l10n.adminPercent((value * 100).round());
}
