import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/async/debouncer.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_kind.dart';
import 'package:sewlect/features/admin/domain/models/bulk_confidence_scale.dart';
import 'package:sewlect/features/admin/domain/models/job_parameters.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_audit_lookups.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_job_starter.dart';
import 'package:sewlect/features/admin/presentation/state/admin_labels.dart';
import 'package:sewlect/features/admin/presentation/state/admin_tuning.dart';
import 'package:sewlect/features/admin/presentation/state/start_outcome.dart';
import 'package:sewlect/features/admin/presentation/widgets/admin_confirm.dart';
import 'package:sewlect/features/admin/presentation/widgets/bulk_confidence_picker.dart';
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
  final Debouncer _debouncer = Debouncer(AdminTuning.previewDebounce);
  int _index = BulkConfidenceScale.defaultIndex;

  /// The percent the preview was last asked for. It trails [_index] by the
  /// debounce.
  int _asked = BulkConfidenceScale.defaultIndex;
  int? _count;
  String? _failure;

  @override
  void dispose() {
    _debouncer.dispose();
    super.dispose();
  }

  void _slide(int index) {
    _debouncer.run(() {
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
        .startKind(
          AdminJobKind.auditBulkApply,
          JobParameters(
            minConfidence: BulkConfidenceScale.minConfidenceAt(_index),
          ),
        );
    if (!mounted) {
      return;
    }
    if (outcome case JobStarted(:final job)) {
      Navigator.of(context).pop(job.id);
      return;
    }
    setState(() => _failure = l10n.startOutcomeText(outcome));
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final fresh = ref.watch(adminBulkPreviewProvider(_asked)).value;
    final starting = ref.watch(adminJobStarterProvider);
    _count = fresh?.audits ?? _count;
    final count = _count ?? 0;
    final stale = _index != _asked || fresh == null;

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
          BulkConfidencePicker(index: _index, asked: _asked, onChanged: _slide),
          if (_failure case final failure?) ...[
            SizedBox(height: spacing.s12),
            SewlectNotice(message: failure),
          ],
        ],
      ),
    );
  }
}
