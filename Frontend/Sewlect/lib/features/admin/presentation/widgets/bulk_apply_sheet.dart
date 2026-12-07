import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_kind.dart';
import 'package:sewlect/features/admin/domain/models/job_parameters.dart';
import 'package:sewlect/features/admin/domain/models/job_type_info.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_audit_lookups.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_job_starter.dart';
import 'package:sewlect/features/admin/presentation/state/admin_labels.dart';
import 'package:sewlect/features/admin/presentation/state/start_outcome.dart';
import 'package:sewlect/features/admin/presentation/widgets/admin_confirm.dart';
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
  static const floor = 70;
  static const stops = 30;

  int _index = 20;
  String? _failure;

  int get _hundredths => floor + _index;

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
    final preview = ref.read(adminBulkPreviewProvider(_hundredths)).value;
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
        .start(type.first, JobParameters(minConfidence: _hundredths / 100));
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
    final preview = ref.watch(adminBulkPreviewProvider(_hundredths));
    final starting = ref.watch(adminJobStarterProvider);
    final count = preview.value?.audits ?? 0;

    return SewlectSheet(
      primary: SewlectSheetAction(
        label: l10n.adminBulkApply(count),
        busy: starting,
        busyLabel: l10n.adminStarting,
        onPressed: starting || preview.value == null || count == 0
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
            stops: stops,
            index: _index,
            onChanged: (index) => setState(() {
              _index = index;
              _failure = null;
            }),
            semanticLabel: l10n.adminParamMinConfidence,
            valueLabelOf: (index) => l10n.adminPercent(floor + index),
            startLabel: l10n.adminPercent(floor),
            endLabel: l10n.adminPercent(floor + stops - 1),
          ),
          SizedBox(height: spacing.s12),
          Semantics(
            liveRegion: true,
            child: Text(
              switch (preview) {
                AsyncValue(:final value?) when value.audits == 0 =>
                  l10n.adminBulkNone,
                AsyncValue(:final value?) => l10n.adminBulkCounts(
                  value.audits,
                  value.changes,
                ),
                AsyncValue(:final error?) when error is AppFailure =>
                  l10n.adminFailureText(error),
                AsyncValue(hasError: true) => l10n.adminUnavailable,
                _ => l10n.adminLoading,
              },
              style: theme.text.labelStrong,
              textAlign: TextAlign.center,
            ),
          ),
          if (_failure case final failure?) ...[
            SizedBox(height: spacing.s12),
            SewlectNotice(message: failure),
          ],
        ],
      ),
    );
  }
}
