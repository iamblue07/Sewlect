import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/error/failure_error_state.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_kind.dart';
import 'package:sewlect/features/admin/domain/enums/audit_check.dart';
import 'package:sewlect/features/admin/domain/enums/job_parameter.dart';
import 'package:sewlect/features/admin/domain/enums/model_role.dart';
import 'package:sewlect/features/admin/domain/enums/wear_profile_mode.dart';
import 'package:sewlect/features/admin/domain/models/bulk_confidence_scale.dart';
import 'package:sewlect/features/admin/domain/models/job_parameters.dart';
import 'package:sewlect/features/admin/domain/models/job_type_info.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_audit_lookups.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_job_starter.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_overview_controller.dart';
import 'package:sewlect/features/admin/presentation/state/admin_labels.dart';
import 'package:sewlect/features/admin/presentation/state/start_outcome.dart';
import 'package:sewlect/features/admin/presentation/state/wear_labels.dart';
import 'package:sewlect/features/admin/presentation/widgets/admin_confirm.dart';
import 'package:sewlect/features/admin/presentation/widgets/bulk_retire_sheet.dart';
import 'package:sewlect/features/admin/presentation/widgets/low_confidence_note.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

/// Opens the start sheet. Returns the id of the job to look at: the one just
/// started, or the one that is in the way.
Future<String?> showStartJobSheet(
  BuildContext context, {
  required AdminJobKind kind,
  String? model,
}) => showSewlectSheet<String>(
  context: context,
  useRootNavigator: true,
  builder: (_) => StartJobSheet(kind: kind, initialModel: model),
);

/// Starts one type of job, with the parameters that type accepts.
class StartJobSheet extends ConsumerStatefulWidget {
  const new({required this.kind, this.initialModel, super.key});

  final AdminJobKind kind;
  final String? initialModel;

  @override
  ConsumerState<StartJobSheet> createState() => _StartJobSheetState();
}

class _StartJobSheetState extends ConsumerState<StartJobSheet> {
  static const _defaultThreshold = '0.50';

  late String? _model = widget.initialModel;
  final TextEditingController _limit = TextEditingController();
  final Map<AuditCheck, TextEditingController> _thresholds = {
    for (final check in AuditCheck.values) check: TextEditingController(),
  };
  bool _reaudit = false;
  bool _dryRun = true;
  WearProfileMode _mode = WearProfileMode.newPieces;
  int _confidenceIndex = BulkConfidenceScale.defaultIndex;

  /// The percent the preview was last asked for. It trails
  /// [_confidenceIndex] by the debounce.
  int _confidenceAsked = BulkConfidenceScale.defaultIndex;
  Timer? _debounce;
  ({int audits, int changes})? _counts;
  bool _invalid = false;
  StartOutcome? _outcome;

  void _slideConfidence(int index) {
    _debounce?.cancel();
    _debounce = Timer(BulkRetireSheet.debounce, () {
      // A sheet on its way out asks for nothing.
      if (ModalRoute.of(context)?.isActive ?? true) {
        setState(() => _confidenceAsked = index);
      }
    });
    setState(() => _confidenceIndex = index);
  }

  /// Whether the count on screen is not the one for the percent that would be
  /// sent.
  bool _confidenceStale() {
    final preview = ref.watch(adminBulkPreviewProvider(_confidenceAsked));
    return _confidenceIndex != _confidenceAsked ||
        (preview.value == null && !preview.hasError);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _limit.dispose();
    for (final controller in _thresholds.values) {
      controller.dispose();
    }
    super.dispose();
  }

  double? _threshold(AuditCheck check) {
    final text = _thresholds[check]!.text.trim().replaceAll(',', '.');
    return text.isEmpty ? null : double.tryParse(text);
  }

  bool _thresholdInvalid(AuditCheck check) {
    final text = _thresholds[check]!.text.trim();
    if (text.isEmpty) {
      return false;
    }
    final value = _threshold(check);
    return value == null || value < 0 || value > 1;
  }

  Future<void> _start(JobTypeInfo type) async {
    final accepts = type.parameters;
    final invalid =
        accepts.contains(JobParameter.thresholds) &&
        AuditCheck.values.any(_thresholdInvalid);
    if (invalid) {
      setState(() => _invalid = true);
      return;
    }
    final thresholds = {
      for (final check in AuditCheck.values)
        if (accepts.contains(JobParameter.thresholds) &&
            _threshold(check) != null)
          check.thresholdKey: _threshold(check)!,
    };
    final parameters = JobParameters(
      limit: accepts.contains(JobParameter.limit)
          ? int.tryParse(_limit.text.trim())
          : null,
      model: accepts.contains(JobParameter.model) ? _model : null,
      thresholds: thresholds.isEmpty ? null : thresholds,
      minConfidence: accepts.contains(JobParameter.minConfidence)
          ? BulkConfidenceScale.minConfidenceAt(_confidenceIndex)
          : null,
      reaudit: accepts.contains(JobParameter.reaudit) && _reaudit ? true : null,
      dryRun: accepts.contains(JobParameter.dryRun) ? _dryRun : null,
      mode: accepts.contains(JobParameter.mode) ? _mode : null,
    );
    final confirmed = await confirmJobStart(
      context,
      widget.kind,
      body: _consequence(parameters),
    );
    if (!confirmed || !mounted) {
      return;
    }
    final outcome = await ref
        .read(adminJobStarterProvider.notifier)
        .start(type, parameters);
    if (!mounted) {
      return;
    }
    if (outcome case JobStarted(:final job)) {
      Navigator.of(context).pop(job.id);
      return;
    }
    setState(() => _outcome = outcome);
  }

  /// What the job will do, for the confirmation.
  String? _consequence(JobParameters parameters) {
    final l10n = context.l10n;
    final model =
        parameters.model ??
        ref
            .read(adminOverviewControllerProvider)
            .value
            ?.models
            .roleOf(ModelRole.embedding)
            ?.activeModel;
    return switch (widget.kind) {
      AdminJobKind.embedMissing => l10n.adminJobStartEmbedMissingBody,
      AdminJobKind.reembedAll when model != null =>
        l10n.adminJobStartReembedBody(model),
      AdminJobKind.catalogAudit => l10n.adminJobStartAuditBody,
      AdminJobKind.auditPinRepair when parameters.dryRun ?? false =>
        l10n.adminJobStartPinRepairDryBody,
      AdminJobKind.auditPinRepair => l10n.adminJobStartPinRepairBody,
      AdminJobKind.wearProfile
          when parameters.mode == WearProfileMode.rulesOnly =>
        l10n.adminJobStartWearRulesBody,
      AdminJobKind.wearProfile => l10n.adminJobStartWearBody,
      AdminJobKind.outfitRescore => l10n.adminJobStartRescoreBody,
      AdminJobKind.clearOutfitCache => l10n.adminJobStartClearCacheBody,
      AdminJobKind.dropRetiredFeedEntries => l10n.adminJobStartDropRetiredBody,
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final types = ref.watch(adminJobTypesProvider);
    final starting = ref.watch(adminJobStarterProvider);

    final heading = Semantics(
      header: true,
      child: Text(
        l10n.jobKindLabel(widget.kind),
        style: theme.text.titleSmall,
        textAlign: TextAlign.center,
      ),
    );

    return switch (types) {
      AsyncValue(:final value?) => _form(context, value, starting, heading),
      AsyncValue(:final error?) => SewlectSheet(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            heading,
            SizedBox(height: spacing.s12),
            FailureErrorState(
              error: error,
              retrying: types.isLoading,
              onRetry: () => ref.invalidate(adminJobTypesProvider),
              compact: true,
            ),
          ],
        ),
      ),
      _ => SewlectSheet(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            heading,
            SizedBox(height: spacing.s12),
            SewlectProgressBar(value: null, semanticLabel: l10n.adminLoading),
          ],
        ),
      ),
    };
  }

  Widget _form(
    BuildContext context,
    List<JobTypeInfo> types,
    bool starting,
    Widget heading,
  ) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final selected = types
        .where((type) => type.kind == widget.kind)
        .firstOrNull;
    if (selected == null) {
      return SewlectSheet(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            heading,
            SizedBox(height: spacing.s12),
            SewlectNotice(message: l10n.adminUnavailableOther),
          ],
        ),
      );
    }
    final accepts = selected.parameters;
    final embedding = ref
        .watch(adminOverviewControllerProvider)
        .value
        ?.models
        .roleOf(ModelRole.embedding);

    final outcome = _outcome;
    final message = switch (outcome) {
      JobConflict(:final inTheWay) => l10n.adminFailureText(
        const ConflictFailure(),
        inTheWay: inTheWay,
      ),
      JobStartFailed(:final failure) => l10n.adminFailureText(failure),
      _ => null,
    };

    return SewlectSheet(
      primary: SewlectSheetAction(
        label: l10n.adminStartButton,
        busy: starting,
        busyLabel: l10n.adminStarting,
        onPressed:
            starting ||
                (accepts.contains(JobParameter.minConfidence) &&
                    _confidenceStale())
            ? null
            : () => unawaited(_start(selected)),
      ),
      secondary: SewlectSheetAction(
        label: l10n.adminCancel,
        onPressed: () => Navigator.of(context).pop(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          heading,
          if (widget.kind == AdminJobKind.auditPinRepair) ...[
            SizedBox(height: spacing.s8),
            Text(
              l10n.adminPinRepairBody,
              style: theme.text.bodyMuted,
              textAlign: TextAlign.center,
            ),
          ],
          if (accepts.contains(JobParameter.limit)) ...[
            SizedBox(height: spacing.s16),
            SewlectTextField(
              label: l10n.adminParamLimit,
              hint: l10n.adminParamLimitHint,
              controller: _limit,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
          ],
          if (accepts.contains(JobParameter.model) && embedding != null) ...[
            SizedBox(height: spacing.s16),
            Text(l10n.adminParamModel, style: theme.text.labelStrongMuted),
            SizedBox(height: spacing.s8),
            Wrap(
              spacing: spacing.s8,
              runSpacing: spacing.s8,
              children: [
                for (final model in embedding.allowedModels)
                  SewlectChip.selectable(
                    label: model,
                    selected: (_model ?? embedding.activeModel) == model,
                    onChanged: (_) => setState(() => _model = model),
                  ),
              ],
            ),
            if ((_model ?? embedding.activeModel) != embedding.activeModel) ...[
              SizedBox(height: spacing.s8),
              Text(
                l10n.adminParamModelShadowNote,
                style: theme.text.labelMuted,
              ),
            ],
          ],
          if (accepts.contains(JobParameter.thresholds)) ...[
            SizedBox(height: spacing.s16),
            Text(l10n.adminParamThresholds, style: theme.text.labelStrongMuted),
            SizedBox(height: spacing.s8),
            for (final check in AuditCheck.values) ...[
              SewlectTextField(
                label: l10n.checkLabel(check),
                hint: l10n.adminParamThresholdDefault(_defaultThreshold),
                controller: _thresholds[check],
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                error: _invalid && _thresholdInvalid(check)
                    ? l10n.adminParamThresholdInvalid
                    : null,
              ),
              SizedBox(height: spacing.s8),
            ],
          ],
          if (accepts.contains(JobParameter.reaudit)) ...[
            SizedBox(height: spacing.s8),
            SewlectChip.selectable(
              label: l10n.adminParamReaudit,
              selected: _reaudit,
              onChanged: (value) => setState(() => _reaudit = value),
            ),
            SizedBox(height: spacing.s8),
            Text(
              l10n.adminParamReauditNote,
              style: _reaudit
                  ? theme.text.label.copyWith(color: theme.colors.error)
                  : theme.text.labelMuted,
            ),
          ],
          if (accepts.contains(JobParameter.dryRun)) ...[
            SizedBox(height: spacing.s16),
            SewlectChip.selectable(
              key: const ValueKey('param-dry-run'),
              label: l10n.adminParamDryRun,
              selected: _dryRun,
              onChanged: (value) => setState(() => _dryRun = value),
            ),
            SizedBox(height: spacing.s8),
            Text(l10n.adminParamDryRunNote, style: theme.text.labelMuted),
          ],
          if (accepts.contains(JobParameter.mode)) ...[
            SizedBox(height: spacing.s16),
            Text(l10n.adminParamMode, style: theme.text.labelStrongMuted),
            SizedBox(height: spacing.s8),
            SewlectSegmentedControl(
              segments: [
                for (final mode in WearProfileMode.values)
                  l10n.wearProfileModeLabel(mode),
              ],
              selectedIndex: _mode.index,
              onChanged: (index) =>
                  setState(() => _mode = WearProfileMode.values[index]),
            ),
            SizedBox(height: spacing.s8),
            Text(
              l10n.wearProfileModeNote(_mode),
              style: _mode == WearProfileMode.everything
                  ? theme.text.label.copyWith(color: theme.colors.error)
                  : theme.text.labelMuted,
            ),
          ],
          if (accepts.contains(JobParameter.minConfidence)) ...[
            SizedBox(height: spacing.s16),
            _confidence(context),
          ],
          if (message != null) ...[
            SizedBox(height: spacing.s16),
            Semantics(liveRegion: true, child: SewlectNotice(message: message)),
            if (outcome case JobConflict(:final inTheWay?))
              SewlectButton.text(
                label: l10n.adminConflictOpen,
                onPressed: () => Navigator.of(context).pop(inTheWay.id),
              ),
          ],
        ],
      ),
    );
  }

  Widget _confidence(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final preview = ref.watch(adminBulkPreviewProvider(_confidenceAsked));
    final fresh = preview.value;
    if (fresh != null) {
      _counts = (audits: fresh.audits, changes: fresh.changes);
    }
    final counts = _counts;
    final stale = _confidenceIndex != _confidenceAsked || fresh == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.adminParamMinConfidence, style: theme.text.labelStrongMuted),
        SizedBox(height: spacing.s8),
        SewlectTapeSlider(
          stops: BulkConfidenceScale.stops,
          index: _confidenceIndex,
          onChanged: _slideConfidence,
          semanticLabel: l10n.adminParamMinConfidence,
          valueLabelOf: l10n.adminPercent,
          startLabel: l10n.adminPercent(BulkConfidenceScale.startPercent),
          endLabel: l10n.adminPercent(BulkConfidenceScale.endPercent),
        ),
        SizedBox(height: spacing.s8),
        Opacity(
          opacity: stale && counts != null ? 0.4 : 1,
          child: Text(
            counts == null
                ? l10n.adminLoading
                : l10n.adminBulkCounts(counts.audits, counts.changes),
            style: theme.text.labelStrong,
            textAlign: TextAlign.center,
          ),
        ),
        LowConfidenceNote(index: _confidenceIndex),
      ],
    );
  }
}
