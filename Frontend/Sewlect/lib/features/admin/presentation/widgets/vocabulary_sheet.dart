import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/failure_error_state.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/admin/domain/enums/audit_attribute.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_audit_lookups.dart';
import 'package:sewlect/features/admin/presentation/state/admin_labels.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

/// Picks a value an attribute already has in the catalog. Returns it, or null
/// when the admin backs out.
Future<String?> showVocabularySheet(
  BuildContext context, {
  required AuditAttribute attribute,
  String? selected,
}) => showSewlectSheet<String>(
  context: context,
  useRootNavigator: true,
  builder: (_) => VocabularySheet(attribute: attribute, selected: selected),
);

class VocabularySheet extends ConsumerStatefulWidget {
  const new({required this.attribute, this.selected, super.key});

  final AuditAttribute attribute;
  final String? selected;

  @override
  ConsumerState<VocabularySheet> createState() => _VocabularySheetState();
}

class _VocabularySheetState extends ConsumerState<VocabularySheet> {
  static const _shown = 40;

  final TextEditingController _query = TextEditingController();

  @override
  void initState() {
    super.initState();
    _query.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final values = ref.watch(adminVocabularyProvider(widget.attribute));
    final format = NumberFormat.decimalPattern(l10n.localeName);
    final needle = _query.text.trim().toLowerCase();

    return SewlectSheet(
      secondary: SewlectSheetAction(
        label: l10n.adminCancel,
        onPressed: () => Navigator.of(context).pop(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.adminVocabularyTitle(l10n.attributeLabel(widget.attribute)),
              style: theme.text.titleSmall,
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: spacing.s12),
          SewlectTextField(
            label: l10n.adminVocabularySearch,
            controller: _query,
          ),
          SizedBox(height: spacing.s8),
          switch (values) {
            AsyncValue(:final value?) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final entry
                    in value
                        .where(
                          (entry) =>
                              needle.isEmpty ||
                              entry.value.toLowerCase().contains(needle),
                        )
                        .take(_shown))
                  SewlectListRow(
                    label: entry.value,
                    value: format.format(entry.frequency),
                    trailing: entry.value == widget.selected
                        ? SewlectListRowTrailing.none
                        : SewlectListRowTrailing.chevron,
                    onPressed: () => Navigator.of(context).pop(entry.value),
                  ),
              ],
            ),
            AsyncValue(:final error?) => FailureErrorState(
              error: error,
              retrying: values.isLoading,
              compact: true,
              onRetry: () =>
                  ref.invalidate(adminVocabularyProvider(widget.attribute)),
            ),
            _ => SewlectProgressBar(
              value: null,
              semanticLabel: l10n.adminLoading,
            ),
          },
        ],
      ),
    );
  }
}
