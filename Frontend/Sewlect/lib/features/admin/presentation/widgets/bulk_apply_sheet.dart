import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_kind.dart';
import 'package:sewlect/features/admin/domain/models/bulk_confidence_scale.dart';
import 'package:sewlect/features/admin/domain/models/job_parameters.dart';
import 'package:sewlect/features/admin/domain/models/job_type_info.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_audit_lookups.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_job_starter.dart';
import 'package:sewlect/features/admin/presentation/state/admin_labels.dart';
import 'package:sewlect/features/admin/presentation/state/start_outcome.dart';
import 'package:sewlect/features/admin/presentation/widgets/admin_confirm.dart';
import 'package:sewlect/features/admin/presentation/widgets/bulk_retire_sheet.dart';
import 'package:sewlect/features/admin/presentation/widgets/low_confidence_note.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

/// Opens the bulk apply sheet. Returns the id of the job it started.
Future<String?> showBulkApplySheet(BuildContext context) =>
    showSewlectSheet<String>(
      context: context,
      useRootNavigator: true,
      builder: (_) => const BulkApplySheet(),
    );

class BulkApplySheet extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<BulkApplySheet> createState() => _BulkApplySheetState();
}

class _BulkApplySheetState extends ConsumerState<BulkApplySheet> {
  static const _staleOpacity = 0.4;

  int _index = BulkConfidenceScale.defaultIndex;

  /// The percent the preview was last asked for. It trails [_index] by the
  /// debounce.
  int _asked = BulkConfidenceScale.defaultIndex;
  Timer? _debounce;
  ({int audits, int changes})? _counts;
  String? _failure;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _slide(int index) {
    _debounce?.cancel();
    _debounce = Timer(BulkRetireSheet.debounce, () {
      // A sheet on its way out asks for nothing.
      if (ModalRoute.of(context)?.isActive ?? true) {
        setState(() => _asked = index);
      }
    });
    setState(() {
      _index = index;
      _failure = null;
    });
  }

  Future<void> _apply() async {
    final l10n = context.l10n;
    List<JobTypeInfo> types;
    try {
      types = await ref.read(adminJobTypesProvider.future);
    } on Object {
      types = const [];
    }
    if (!mounted) {
      return;
    }
    final type = types.where((t) => t.kind == AdminJobKind.auditBulkApply);
    if (type.isEmpty) {
      setState(() => _failure = l10n.adminUnavailable);
      return;
    }
    final preview = ref.read(adminBulkPreviewProvider(_asked)).value;
    final confirmed = await confirmJobStart(
      context,
      AdminJobKind.auditBulkApply,
      body: preview == null
          ? null
          : l10n.adminBulkCounts(preview.audits, preview.changes),
    );
    if (!confirmed || !mounted) {
      return;
    }
    final outcome = await ref
        .read(adminJobStarterProvider.notifier)
        .start(
          type.first,
          JobParameters(
            minConfidence: BulkConfidenceScale.minConfidenceAt(_index),
          ),
        );
    if (!mounted) {
      return;
    }
    switch (outcome) {
      case JobStarted(:final job):
        Navigator.of(context).pop(job.id);
      case JobConflict(:final inTheWay):
        setState(
          () => _failure = l10n.adminFailureText(
            const ConflictFailure(),
            inTheWay: inTheWay,
          ),
        );
      case JobStartFailed(:final failure):
        setState(() => _failure = l10n.adminFailureText(failure));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final preview = ref.watch(adminBulkPreviewProvider(_asked));
    final starting = ref.watch(adminJobStarterProvider);
    final fresh = preview.value;
    if (fresh != null) {
      _counts = (audits: fresh.audits, changes: fresh.changes);
    }
    final counts = _counts;
    final count = counts?.audits ?? 0;
    final stale = _index != _asked || fresh == null;
    final error = stale && counts == null ? preview.error : null;

    return SewlectSheet(
      primary: SewlectSheetAction(
        label: l10n.adminBulkApply(count),
        busy: starting,
        busyLabel: l10n.adminStarting,
        onPressed: starting || stale || count == 0
            ? null
            : () => unawaited(_apply()),
      ),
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
              l10n.adminBulkTitle,
              style: theme.text.titleSmall,
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: spacing.s8),
          Text(
            l10n.adminBulkBody,
            style: theme.text.bodyMuted,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: spacing.s16),
          SewlectTapeSlider(
            stops: BulkConfidenceScale.stops,
            index: _index,
            onChanged: _slide,
            semanticLabel: l10n.adminParamMinConfidence,
            valueLabelOf: l10n.adminPercent,
            startLabel: l10n.adminPercent(BulkConfidenceScale.startPercent),
            endLabel: l10n.adminPercent(BulkConfidenceScale.endPercent),
          ),
          SizedBox(height: spacing.s12),
          Semantics(
            liveRegion: true,
            child: Opacity(
              opacity: stale && counts != null ? _staleOpacity : 1,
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
          LowConfidenceNote(index: _index),
          if (_failure case final failure?) ...[
            SizedBox(height: spacing.s12),
            SewlectNotice(message: failure),
          ],
        ],
      ),
    );
  }
}
