import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/admin/domain/models/bulk_confidence_scale.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_audit_lookups.dart';
import 'package:sewlect/features/admin/presentation/state/admin_labels.dart';
import 'package:sewlect/features/admin/presentation/widgets/low_confidence_note.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

/// The minimum confidence of a bulk apply: the slider, what the server says
/// that confidence would take, and the note when it is low.
class BulkConfidencePicker extends ConsumerStatefulWidget {
  const new({
    required this.index,
    required this.asked,
    required this.onChanged,
    this.label,
    super.key,
  });

  /// The slider's index, which is the percent.
  final int index;

  /// The index the preview was last asked for. It trails [index] while the
  /// slider moves.
  final int asked;
  final ValueChanged<int> onChanged;

  /// Shown above the slider when the picker sits among other fields, which
  /// also spaces it like them.
  final String? label;

  @override
  ConsumerState<BulkConfidencePicker> createState() =>
      _BulkConfidencePickerState();
}

class _BulkConfidencePickerState extends ConsumerState<BulkConfidencePicker> {
  ({int audits, int changes})? _counts;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final label = widget.label;
    final preview = ref.watch(adminBulkPreviewProvider(widget.asked));
    final fresh = preview.value;
    if (fresh != null) {
      _counts = (audits: fresh.audits, changes: fresh.changes);
    }
    final counts = _counts;
    final stale = widget.index != widget.asked || fresh == null;
    final error = stale && counts == null ? preview.error : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label != null) ...[
          Text(label, style: theme.text.labelStrongMuted),
          SizedBox(height: spacing.s8),
        ],
        SewlectTapeSlider(
          stops: BulkConfidenceScale.stops,
          index: widget.index,
          onChanged: widget.onChanged,
          semanticLabel: l10n.adminParamMinConfidence,
          valueLabelOf: l10n.adminPercent,
          startLabel: l10n.adminPercent(BulkConfidenceScale.startPercent),
          endLabel: l10n.adminPercent(BulkConfidenceScale.endPercent),
        ),
        SizedBox(height: label == null ? spacing.s12 : spacing.s8),
        Semantics(
          liveRegion: true,
          child: Opacity(
            opacity: stale && counts != null
                ? theme.admin.staleCountOpacity
                : 1,
            child: Text(
              switch (error) {
                final AppFailure failure => l10n.adminFailureText(failure),
                _? => l10n.adminUnavailable,
                null when counts == null => l10n.adminLoading,
                null when counts!.audits == 0 => l10n.adminBulkNone,
                null => l10n.adminBulkCounts(counts!.audits, counts.changes),
              },
              style: theme.text.labelStrong,
              textAlign: TextAlign.center,
            ),
          ),
        ),
        LowConfidenceNote(index: widget.index),
      ],
    );
  }
}
