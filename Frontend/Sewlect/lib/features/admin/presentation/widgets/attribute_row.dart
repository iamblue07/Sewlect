import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/admin/domain/enums/audit_attribute.dart';
import 'package:sewlect/features/admin/domain/models/catalog_audit.dart';
import 'package:sewlect/features/admin/presentation/state/admin_labels.dart';
import 'package:sewlect/features/admin/presentation/state/audit_queue_state.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

/// A flagged attribute as a garment tag: its value, the judge's note, and the
/// ways to change it.
class AttributeRow extends StatelessWidget {
  const new({
    required this.audit,
    required this.attribute,
    required this.draft,
    required this.onToggle,
    required this.onPick,
    required this.onClear,
    required this.onChange,
    super.key,
  });

  final CatalogAudit audit;
  final AuditAttribute attribute;
  final AuditDraft draft;

  /// Switches the judge's suggestion off or back on.
  final VoidCallback onToggle;
  final ValueChanged<String> onPick;
  final VoidCallback onClear;

  /// Opens the vocabulary.
  final VoidCallback onChange;

  static const _quickPicks = 3;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final suggestion = audit.suggestionFor(attribute);
    final current = audit.currentValueOf(attribute);
    final proposed = audit.proposedFor(attribute);
    final edited = draft.edits[attribute];
    final target = edited ?? proposed;
    final on = draft.isOn(attribute);
    final pending = target != null && on;
    final shownCurrent = current ?? l10n.adminAuditNotSet;
    final picks = [
      for (final option in suggestion?.top ?? const <RankedOption>[])
        if (option.value != current && option.value != suggestion?.suggested)
          option,
    ].take(_quickPicks).toList();
    final percent = suggestion == null
        ? 0
        : (suggestion.confidence * 100).round();

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(
          color: pending ? theme.colors.azure : theme.colors.seam,
        ),
        borderRadius: BorderRadius.circular(theme.radii.smallTile),
      ),
      child: Padding(
        padding: EdgeInsets.all(spacing.s12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.attributeLabel(attribute),
                    style: theme.text.labelStrongMuted,
                  ),
                ),
                if (proposed != null)
                  SewlectChip.toggle(
                    label: on
                        ? l10n.adminAuditUsingChange
                        : l10n.adminAuditUseChange,
                    selected: on,
                    onChanged: (_) => onToggle(),
                  ),
              ],
            ),
            SizedBox(height: spacing.s4),
            Text(
              target == null
                  ? shownCurrent
                  : l10n.adminAuditChange(shownCurrent, target),
              style: target == null || on
                  ? theme.text.bodyLarge
                  : theme.text.bodyLargeMuted.copyWith(
                      decoration: TextDecoration.lineThrough,
                    ),
            ),
            SizedBox(height: spacing.s4),
            Text(
              switch (suggestion) {
                _ when edited != null => l10n.adminAuditEdited,
                null => l10n.adminAuditNoSuggestion,
                _ when proposed == null => l10n.adminAuditKeeps(percent),
                _ => l10n.adminAuditConfidence(percent),
              },
              semanticsLabel: edited == null && proposed != null
                  ? l10n.adminAuditConfidenceLabel(percent)
                  : null,
              style: theme.text.labelMuted,
            ),
            if (picks.isNotEmpty) ...[
              SizedBox(height: spacing.s8),
              Wrap(
                spacing: spacing.s8,
                runSpacing: spacing.s8,
                children: [
                  for (final option in picks)
                    SewlectChip.selectable(
                      label: l10n.adminAuditQuickPick(
                        option.value,
                        (option.probability * 100).round(),
                      ),
                      selected: edited == option.value,
                      onChanged: (_) => edited == option.value
                          ? onClear()
                          : onPick(option.value),
                    ),
                ],
              ),
            ],
            Align(
              alignment: Alignment.centerRight,
              child: SewlectButton.text(
                label: l10n.adminAuditEdit,
                size: SewlectButtonSize.compact,
                onPressed: onChange,
              ),
            ),
            if (attribute.movesCategory)
              Text(
                l10n.adminAuditCategoryFollows,
                style: theme.text.labelMuted,
              ),
          ],
        ),
      ),
    );
  }
}
