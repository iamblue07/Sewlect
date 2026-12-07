import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/failure_error_state.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/core/polling/polling_visibility.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_kind.dart';
import 'package:sewlect/features/admin/domain/models/admin_overview.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_overview_controller.dart';
import 'package:sewlect/features/admin/presentation/widgets/admin_confirm.dart';
import 'package:sewlect/features/admin/presentation/widgets/admin_scaffold.dart';
import 'package:sewlect/features/admin/presentation/widgets/catalog_health_card.dart';
import 'package:sewlect/features/admin/presentation/widgets/job_card.dart';
import 'package:sewlect/features/admin/presentation/widgets/models_summary_card.dart';
import 'package:sewlect/features/admin/presentation/widgets/start_job_sheet.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class AdminOverviewPage extends ConsumerStatefulWidget {
  const new({
    required this.onBack,
    required this.onOpenJobs,
    required this.onOpenJob,
    required this.onOpenModels,
    required this.onOpenAudit,
    super.key,
  });

  final VoidCallback onBack;
  final VoidCallback onOpenJobs;
  final ValueChanged<String> onOpenJob;
  final VoidCallback onOpenModels;
  final VoidCallback onOpenAudit;

  @override
  ConsumerState<AdminOverviewPage> createState() => _AdminOverviewPageState();
}

class _AdminOverviewPageState extends ConsumerState<AdminOverviewPage> {
  Future<void> _start({AdminJobKind? kind}) async {
    final id = await showStartJobSheet(context, kind: kind);
    if (id != null && mounted) {
      widget.onOpenJob(id);
    }
  }

  Future<void> _cancel(String jobId) async {
    final confirmed = await confirmJobCancel(context);
    if (confirmed && mounted) {
      await ref.read(adminOverviewControllerProvider.notifier).cancelJob(jobId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final overview = ref.watch(adminOverviewControllerProvider);
    final controller = ref.read(adminOverviewControllerProvider.notifier);

    return PollingVisibility(
      subject: 'overview',
      onVisibility: (visible) => controller.setVisible(visible: visible),
      child: AdminScaffold(
        title: l10n.adminConsoleTitle,
        onBack: widget.onBack,
        child: switch (overview) {
          AsyncValue(:final value?) => AdminScroll(
            onRefresh: controller.refresh,
            children: _sections(context, value),
          ),
          AsyncValue(:final error?) => Center(
            child: Padding(
              padding: EdgeInsets.all(context.sewlect.spacing.screenGutter),
              child: FailureErrorState(
                error: error,
                retrying: overview.isLoading,
                onRetry: () => ref.invalidate(adminOverviewControllerProvider),
              ),
            ),
          ),
          _ => Center(
            child: Padding(
              padding: EdgeInsets.all(context.sewlect.spacing.screenGutter),
              child: SewlectProgressBar(
                value: null,
                semanticLabel: l10n.adminLoading,
              ),
            ),
          ),
        },
      ),
    );
  }

  List<Widget> _sections(BuildContext context, AdminOverview overview) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final controller = ref.read(adminOverviewControllerProvider.notifier);
    final missing = overview.catalog.missingEmbedding;
    final format = NumberFormat.decimalPattern(l10n.localeName);

    return [
      if (overview.jobs.isEmpty)
        SewlectSectionCard(
          title: l10n.adminRunningJobs,
          child: Text(l10n.adminNoRunningJobs, style: theme.text.bodyMuted),
        )
      else
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(l10n.adminRunningJobs, style: theme.text.titleSmall),
            ),
            for (final job in overview.jobs) ...[
              SizedBox(height: spacing.s8),
              JobCard(
                job: job,
                cancelling: controller.isCancelling(job.id),
                resuming: controller.isResuming(job.id),
                onOpen: () => widget.onOpenJob(job.id),
                onCancel: () => unawaited(_cancel(job.id)),
                onResume: () => unawaited(controller.resumeJob(job.id)),
              ),
            ],
          ],
        ),
      CatalogHealthCard(
        catalog: overview.catalog,
        onReview: widget.onOpenAudit,
      ),
      ModelsSummaryCard(models: overview.models, onOpen: widget.onOpenModels),
      SewlectSectionCard(
        title: l10n.adminHealthHeading,
        child: Column(
          children: [
            SewlectListRow(
              label: l10n.adminRedis,
              value: overview.health.redisUp
                  ? l10n.adminRedisUp
                  : l10n.adminRedisDown,
              trailing: SewlectListRowTrailing.none,
            ),
            if (overview.health.databaseSizeBytes case final bytes?)
              SewlectListRow(
                label: l10n.adminDatabase,
                value: l10n.adminDatabaseSize(
                  format.format((bytes / (1024 * 1024)).round()),
                ),
                trailing: SewlectListRowTrailing.none,
              ),
          ],
        ),
      ),
      SewlectSectionCard(
        title: l10n.adminQuickActions,
        child: Column(
          children: [
            if (missing > 0)
              SewlectListRow(
                label: l10n.adminActionEmbedMissing(format.format(missing)),
                leading: SewlectIconName.spark,
                onPressed: () =>
                    unawaited(_start(kind: AdminJobKind.embedMissing)),
              ),
            SewlectListRow(
              label: l10n.adminActionAudit,
              leading: SewlectIconName.spark,
              onPressed: () =>
                  unawaited(_start(kind: AdminJobKind.catalogAudit)),
            ),
            SewlectListRow(
              label: l10n.adminActionClearCache,
              leading: SewlectIconName.hanger,
              onPressed: () =>
                  unawaited(_start(kind: AdminJobKind.clearOutfitCache)),
            ),
            SewlectListRow(
              label: l10n.adminActionDropRetired,
              leading: SewlectIconName.trash,
              onPressed: () =>
                  unawaited(_start(kind: AdminJobKind.dropRetiredFeedEntries)),
            ),
          ],
        ),
      ),
      SewlectButton.secondary(
        label: l10n.adminSeeJobs,
        expand: true,
        onPressed: widget.onOpenJobs,
      ),
    ];
  }
}
