import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/failure_error_state.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_kind.dart';
import 'package:sewlect/features/admin/domain/enums/admin_section.dart';
import 'package:sewlect/features/admin/domain/enums/audit_verdict.dart';
import 'package:sewlect/features/admin/domain/enums/model_role.dart';
import 'package:sewlect/features/admin/domain/models/admin_job.dart';
import 'package:sewlect/features/admin/domain/models/admin_overview.dart';
import 'package:sewlect/features/admin/domain/models/job_type_info.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_job_starter.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_section_controller.dart';
import 'package:sewlect/features/admin/presentation/state/admin_labels.dart';
import 'package:sewlect/features/admin/presentation/state/admin_section_state.dart';
import 'package:sewlect/features/admin/presentation/state/section_status.dart';
import 'package:sewlect/features/admin/presentation/widgets/admin_confirm.dart';
import 'package:sewlect/features/admin/presentation/widgets/bulk_apply_sheet.dart';
import 'package:sewlect/features/admin/presentation/widgets/bulk_retire_sheet.dart';
import 'package:sewlect/features/admin/presentation/widgets/catalog_tape.dart';
import 'package:sewlect/features/admin/presentation/widgets/job_card.dart';
import 'package:sewlect/features/admin/presentation/widgets/job_history_row.dart';
import 'package:sewlect/features/admin/presentation/widgets/model_setting.dart';
import 'package:sewlect/features/admin/presentation/widgets/shadow_block.dart';
import 'package:sewlect/features/admin/presentation/widgets/start_job_sheet.dart';
import 'package:sewlect/features/admin/presentation/widgets/users_section.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

/// One feature of the console, in a single card: header, numbers, settings,
/// actions, the running job and the latest ones, stitched apart.
class ConsoleSection extends ConsumerWidget {
  const new({
    required this.section,
    required this.overview,
    required this.onOpenJob,
    required this.onOpenHistory,
    required this.onOpenAudit,
    super.key,
  });

  final AdminSection section;
  final AdminOverview overview;
  final ValueChanged<String> onOpenJob;
  final ValueChanged<AdminSection> onOpenHistory;
  final VoidCallback onOpenAudit;

  Future<void> _start(
    BuildContext context,
    AdminJobKind kind, {
    String? model,
  }) async {
    final id = await switch (kind) {
      AdminJobKind.auditBulkApply => showBulkApplySheet(context),
      AdminJobKind.auditBulkRetire => showBulkRetireSheet(context),
      _ => showStartJobSheet(context, kind: kind, model: model),
    };
    if (id != null && context.mounted) {
      onOpenJob(id);
    }
  }

  Future<void> _cancel(
    BuildContext context,
    AdminSectionController controller,
    String jobId,
  ) async {
    if (await confirmJobCancel(context)) {
      await controller.cancelJob(jobId);
    }
  }

  Future<void> _resume(
    BuildContext context,
    AdminSectionController controller,
    AdminJob job,
  ) async {
    if (await confirmJobResume(context, job.kind)) {
      await controller.resumeJob(job.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final provider = adminSectionControllerProvider(section);
    final jobs = ref.watch(provider);
    final types = ref.watch(adminJobTypesProvider).value ?? const [];
    final status = SectionStatus.of(section, jobs.value, types);
    final embeddingJobRunning =
        jobs.value?.active.any((job) => job.kind.writesEmbeddings) ?? false;
    final catalog = overview.catalog;
    // A section has one main button. A swap that is ready comes before
    // embedding, and open findings come before auditing more.
    final swapReady =
        overview.models.shadow.canActivate && !embeddingJobRunning;
    final mainAction = switch (section) {
      AdminSection.embeddings when !swapReady && catalog.missingEmbedding > 0 =>
        AdminJobKind.embedMissing,
      AdminSection.audit
          when catalog.flagged == 0 && catalog.audited < catalog.auditable =>
        AdminJobKind.catalogAudit,
      AdminSection.outfitFacts
          when catalog.wearProfiled < catalog.wearProfilable =>
        AdminJobKind.wearProfile,
      _ => null,
    };
    final hasMain =
        mainAction != null ||
        (section == AdminSection.embeddings && swapReady) ||
        (section == AdminSection.audit && catalog.flagged > 0);

    final parts = <Widget>[
      ?_numbers(context),
      ?_settings(context),
      if (section == AdminSection.embeddings)
        ShadowBlock(
          shadow: overview.models.shadow,
          embeddingJobRunning: embeddingJobRunning,
          onFill: _unavailable(types, AdminJobKind.reembedAll) != null
              ? null
              : () => unawaited(
                  _start(context, AdminJobKind.reembedAll, model: _otherModel),
                ),
        ),
      if (section == AdminSection.users) const UsersSection(),
      if (section.kinds.isNotEmpty) _actions(context, types, mainAction),
      if (jobs.value case final state? when state.running.isNotEmpty)
        _running(
          context,
          ref.read(provider.notifier),
          state,
          mainResume: !hasMain,
        ),
      if (section.kinds.isNotEmpty) _history(context, ref, jobs),
    ];

    return GlassSurface(
      radius: theme.radii.panel,
      padding: EdgeInsets.all(theme.profile.cardPadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(section: section, status: status),
          for (final part in parts) ...[
            SizedBox(height: spacing.s16),
            const StitchSeam(),
            SizedBox(height: spacing.s16),
            part,
          ],
        ],
      ),
    );
  }

  String? get _otherModel {
    final embedding = overview.models.roleOf(ModelRole.embedding);
    return embedding?.allowedModels.firstWhere(
      (model) => model != embedding.activeModel,
      orElse: () => embedding.activeModel,
    );
  }

  /// The type's entry when the server can't run it, else null.
  static JobTypeInfo? _unavailable(List<JobTypeInfo> types, AdminJobKind kind) {
    for (final type in types) {
      if (type.kind == kind && !type.available) {
        return type;
      }
    }
    return null;
  }

  Widget? _numbers(BuildContext context) => switch (section) {
    AdminSection.embeddings => CatalogNumbers(catalog: overview.catalog),
    AdminSection.audit => _AuditNumbers(
      catalog: overview.catalog,
      onReview: onOpenAudit,
    ),
    AdminSection.outfitFacts => _WearNumbers(catalog: overview.catalog),
    AdminSection.feed => _FeedNumbers(feed: overview.feed),
    AdminSection.stylist || AdminSection.users => null,
  };

  Widget? _settings(BuildContext context) {
    final theme = context.sewlect;
    final l10n = context.l10n;
    final role = switch (section) {
      AdminSection.embeddings => ModelRole.embedding,
      AdminSection.audit || AdminSection.outfitFacts => ModelRole.classifier,
      AdminSection.stylist => ModelRole.chat,
      AdminSection.feed || AdminSection.users => null,
    };
    final choice = role == null ? null : overview.models.roleOf(role);
    if (choice == null) {
      return null;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ModelSetting(
          choice: choice,
          readOnly: section == AdminSection.outfitFacts,
        ),
        if (section == AdminSection.stylist) ...[
          SewlectListRow(
            label: l10n.adminModelsGuard,
            value: overview.models.guardModel,
            trailing: SewlectListRowTrailing.none,
          ),
          Text(l10n.adminModelsServerSet, style: theme.text.labelMuted),
        ],
      ],
    );
  }

  Widget _actions(
    BuildContext context,
    List<JobTypeInfo> types,
    AdminJobKind? mainAction,
  ) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;

    // Nothing to retire in bulk without a Retire finding.
    final kinds = [
      for (final kind in section.kinds)
        if (kind != AdminJobKind.auditBulkRetire ||
            overview.catalog.openOf(AuditVerdict.retire) > 0)
          kind,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, kind) in kinds.indexed) ...[
          if (index > 0) SizedBox(height: spacing.s8),
          Builder(
            builder: (context) {
              final blocked = _unavailable(types, kind);
              final onPressed = blocked != null
                  ? null
                  : () => unawaited(_start(context, kind));
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (kind == mainAction)
                    SewlectButton.primary(
                      label: l10n.jobActionLabel(kind),
                      expand: true,
                      onPressed: onPressed,
                    )
                  else
                    SewlectButton.secondary(
                      label: l10n.jobActionLabel(kind),
                      expand: true,
                      onPressed: onPressed,
                    ),
                  if (blocked != null) ...[
                    SizedBox(height: spacing.s4),
                    Text(
                      l10n.unavailableReason(blocked.unavailableReason),
                      style: theme.text.labelMuted,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ],
    );
  }

  Widget _running(
    BuildContext context,
    AdminSectionController controller,
    AdminSectionState state, {
    required bool mainResume,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, job) in state.running.indexed) ...[
          if (index > 0) SizedBox(height: context.sewlect.spacing.s8),
          JobCard(
            job: job,
            mainResume: mainResume,
            cancelling: state.acting.contains(job.id) && job.status.active,
            resuming: state.acting.contains(job.id) && job.status.canResume,
            onOpen: () => onOpenJob(job.id),
            onCancel: () => unawaited(_cancel(context, controller, job.id)),
            onResume: () => unawaited(_resume(context, controller, job)),
          ),
        ],
      ],
    );
  }

  Widget _history(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<AdminSectionState> jobs,
  ) {
    final theme = context.sewlect;
    final l10n = context.l10n;
    final provider = adminSectionControllerProvider(section);
    // The running card already shows these.
    final carded = {
      for (final job in jobs.value?.running ?? const <AdminJob>[]) job.id,
    };
    final history = jobs.value?.history ?? const <AdminJob>[];
    final allCarded =
        history.isNotEmpty && history.every((job) => carded.contains(job.id));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!allCarded)
          Semantics(
            header: true,
            child: Text(
              l10n.adminSectionHistory,
              style: theme.text.labelStrongMuted,
            ),
          ),
        ...switch (jobs) {
          AsyncValue(:final value?) when value.history.isEmpty => [
            Text(l10n.adminJobsEmpty, style: theme.text.bodyMuted),
          ],
          AsyncValue(:final value?) => [
            for (final job in value.history)
              if (!carded.contains(job.id))
                JobHistoryRow(
                  job: job,
                  resuming: value.acting.contains(job.id),
                  onOpen: () => onOpenJob(job.id),
                  onResume: () => unawaited(
                    _resume(context, ref.read(provider.notifier), job),
                  ),
                ),
            SewlectButton.text(
              label: l10n.adminShowAll,
              expand: true,
              onPressed: () => onOpenHistory(section),
            ),
          ],
          AsyncValue(:final error?) => [
            FailureErrorState(
              error: error,
              retrying: jobs.isLoading,
              onRetry: () => ref.invalidate(provider),
              compact: true,
            ),
          ],
          _ => [
            SewlectProgressBar(value: null, semanticLabel: l10n.adminLoading),
          ],
        },
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const new({required this.section, required this.status});

  final AdminSection section;
  final SectionStatus status;

  static const _icon = 28.0;

  static Widget _glyph(SewlectTheme theme, SewlectIconName name) =>
      SizedBox.square(
        dimension: _icon,
        child: Center(
          child: SewlectIcon(
            name,
            size: theme.icon.inlineSize,
            color: theme.colors.deepBlue,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    return Row(
      children: [
        switch (section) {
          AdminSection.feed ||
          AdminSection.outfitFacts => _glyph(theme, SewlectIconName.hanger),
          AdminSection.users => _glyph(theme, SewlectIconName.user),
          AdminSection.embeddings ||
          AdminSection.audit ||
          AdminSection.stylist => const AiOrb(size: _icon),
        },
        SizedBox(width: spacing.s12),
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: IntrinsicWidth(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.sectionName(section),
                      style: theme.text.titleSmall,
                    ),
                  ),
                  SizedBox(height: spacing.s4),
                  const StitchSeam(),
                ],
              ),
            ),
          ),
        ),
        SizedBox(width: spacing.s8),
        Text(
          l10n.sectionStatusLabel(status),
          style: switch (status) {
            SectionRunning() => theme.text.labelStrong.copyWith(
              color: theme.colors.azure,
            ),
            SectionNeedsAttention() || SectionUnavailable() =>
              theme.text.labelStrong.copyWith(color: theme.colors.error),
            SectionIdle() => theme.text.labelMuted,
          },
        ),
      ],
    );
  }
}

/// One read-only line: how many outfits "Liked by others" can draw on. The
/// "2+ likes in 30 days" is the backend's default, written here by hand.
class _FeedNumbers extends StatelessWidget {
  const new({required this.feed});

  final FeedOverview feed;

  static String _when(DateTime at) =>
      DateFormat.MMMd().add_Hm().format(at.toLocal());

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final l10n = context.l10n;
    final format = NumberFormat.decimalPattern(l10n.localeName);
    final count = l10n.adminPopularOutfits(
      feed.popularOutfits,
      format.format(feed.popularOutfits),
    );
    final text = switch (feed.popularityRefreshedAt) {
      final at? => '$count ${l10n.adminPopularityRefreshed(_when(at))}',
      null => l10n.adminPopularityPending,
    };
    return Text(
      text,
      style: theme.text.labelMuted,
      textAlign: TextAlign.center,
    );
  }
}

class _WearNumbers extends StatelessWidget {
  const new({required this.catalog});

  final CatalogHealth catalog;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final format = NumberFormat.decimalPattern(l10n.localeName);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TapeProgress(
          value: catalog.wearProfilable <= 0
              ? 0
              : (catalog.wearProfiled / catalog.wearProfilable)
                    .clamp(0, 1)
                    .toDouble(),
          caption: l10n.adminWearProfiled(
            format.format(catalog.wearProfiled),
            format.format(catalog.wearProfilable),
          ),
          semanticLabel: l10n.adminWearProfiledLabel,
        ),
        SizedBox(height: spacing.s4),
        Text(
          l10n.adminWearScope,
          style: theme.text.labelMuted,
          textAlign: TextAlign.center,
        ),
        Text(
          l10n.adminWearAuditNote,
          style: theme.text.labelMuted,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _AuditNumbers extends StatelessWidget {
  const new({required this.catalog, required this.onReview});

  final CatalogHealth catalog;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final format = NumberFormat.decimalPattern(l10n.localeName);
    final flagged = catalog.flagged;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TapeProgress(
          value: catalog.auditable <= 0
              ? 0
              : (catalog.audited / catalog.auditable).clamp(0, 1).toDouble(),
          caption: l10n.adminAudited(
            format.format(catalog.audited),
            format.format(catalog.auditable),
          ),
          semanticLabel: l10n.adminAuditedLabel,
        ),
        SizedBox(height: spacing.s4),
        Text(
          l10n.adminAuditedScope,
          style: theme.text.labelMuted,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: spacing.s12),
        Text(l10n.adminAuditFlags, style: theme.text.labelStrongMuted),
        SizedBox(height: spacing.s8),
        if (flagged == 0)
          Text(l10n.adminNoFlags, style: theme.text.bodyMuted)
        else ...[
          Wrap(
            spacing: spacing.s8,
            runSpacing: spacing.s8,
            children: [
              for (final verdict in [
                AuditVerdict.fix,
                AuditVerdict.review,
                AuditVerdict.retire,
              ])
                SewlectChip.display(
                  label: l10n.adminVerdictCount(
                    l10n.verdictLabel(verdict),
                    catalog.openOf(verdict),
                  ),
                ),
            ],
          ),
          SizedBox(height: spacing.s12),
          SewlectButton.primary(
            label: l10n.adminReviewFindings(flagged),
            expand: true,
            onPressed: onReview,
          ),
        ],
      ],
    );
  }
}
