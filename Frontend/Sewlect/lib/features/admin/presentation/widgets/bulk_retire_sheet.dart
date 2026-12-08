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

/// Opens the bulk retire sheet. Returns the id of the job it started.
Future<String?> showBulkRetireSheet(BuildContext context) =>
    showSewlectSheet<String>(
      context: context,
      useRootNavigator: true,
      builder: (_) => const BulkRetireSheet(),
    );

class BulkRetireSheet extends ConsumerStatefulWidget {
  const new({super.key});

  static const debounce = Duration(milliseconds: 300);

  @override
  ConsumerState<BulkRetireSheet> createState() => _BulkRetireSheetState();
}

class _BulkRetireSheetState extends ConsumerState<BulkRetireSheet> {
  static const _step = 5;
  static const _stops = 11;
  static const _initialIndex = 4;
  static const _staleOpacity = 0.4;

  int _index = _initialIndex;

  /// The stop the preview was last asked for.
  int _asked = _initialIndex;
  Timer? _debounce;
  int? _count;
  String? _failure;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _slide(int index) {
    _debounce?.cancel();
    _debounce = Timer(
      BulkRetireSheet.debounce,
      () => setState(() => _asked = index),
    );
    setState(() {
      _index = index;
      _failure = null;
    });
  }

  Future<void> _retire(int count) async {
    final l10n = context.l10n;
    final maxScore = _index * _step / 100;
    final confirmed = await confirmJobStart(
      context,
      AdminJobKind.auditBulkRetire,
      body: l10n.adminBulkRetireConfirmBody(count),
    );
    if (!confirmed || !mounted) {
      return;
    }
    List<JobTypeInfo> types;
    try {
      types = await ref.read(adminJobTypesProvider.future);
    } on Object {
      types = const [];
    }
    if (!mounted) {
      return;
    }
    final type = types.where((t) => t.kind == AdminJobKind.auditBulkRetire);
    if (type.isEmpty) {
      setState(() => _failure = l10n.adminUnavailable);
      return;
    }
    final outcome = await ref
        .read(adminJobStarterProvider.notifier)
        .start(type.first, JobParameters(maxScore: maxScore));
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
    final preview = ref.watch(adminBulkRetirePreviewProvider(_asked * _step));
    final starting = ref.watch(adminJobStarterProvider);
    _count = preview.value?.audits ?? _count;
    final count = _count;
    final stale = _index != _asked || preview.value == null;
    final error = !stale ? null : preview.error;

    return SewlectSheet(
      primary: SewlectSheetAction(
        label: l10n.adminBulkRetireButton(count ?? 0),
        busy: starting,
        busyLabel: l10n.adminStarting,
        onPressed: starting || stale || count == null || count == 0
            ? null
            : () => unawaited(_retire(count)),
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
              l10n.adminJobBulkRetire,
              style: theme.text.titleSmall,
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: spacing.s8),
          Text(
            l10n.adminBulkRetireBody,
            style: theme.text.bodyMuted,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: spacing.s16),
          ExcludeSemantics(
            child: Text(
              l10n.adminAtMostPercent(_index * _step),
              style: theme.text.titleSmall,
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: spacing.s8),
          SewlectTapeSlider(
            stops: _stops,
            index: _index,
            onChanged: _slide,
            semanticLabel: l10n.adminParamMaxScore,
            valueLabelOf: (index) => l10n.adminAtMostPercent(index * _step),
            startLabel: l10n.adminPercent(0),
            endLabel: l10n.adminPercent((_stops - 1) * _step),
          ),
          SizedBox(height: spacing.s12),
          Semantics(
            liveRegion: true,
            child: Opacity(
              opacity: stale && count != null && error == null
                  ? _staleOpacity
                  : 1,
              child: Text(
                switch (error) {
                  final AppFailure failure => l10n.adminFailureText(failure),
                  _? => l10n.adminUnavailable,
                  null when count == null => l10n.adminLoading,
                  null when count == 0 => l10n.adminBulkRetireNone,
                  null => l10n.adminBulkRetireCount(count!),
                },
                style: theme.text.labelStrong,
                textAlign: TextAlign.center,
              ),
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
