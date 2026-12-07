import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/app_failure_messages.dart';
import 'package:sewlect/core/error/failure_error_state.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/core/polling/polling_visibility.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_jobs_controller.dart';
import 'package:sewlect/features/admin/presentation/state/admin_jobs_state.dart';
import 'package:sewlect/features/admin/presentation/widgets/admin_confirm.dart';
import 'package:sewlect/features/admin/presentation/widgets/admin_scaffold.dart';
import 'package:sewlect/features/admin/presentation/widgets/job_card.dart';
import 'package:sewlect/features/admin/presentation/widgets/start_job_sheet.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class AdminJobsPage extends ConsumerWidget {
  const new({required this.onBack, required this.onOpenJob, super.key});

  final VoidCallback onBack;
  final ValueChanged<String> onOpenJob;

  Future<void> _start(BuildContext context) async {
    final id = await showStartJobSheet(context);
    if (id != null && context.mounted) {
      onOpenJob(id);
    }
  }

  Future<void> _cancel(
    BuildContext context,
    AdminJobsController controller,
    String jobId,
  ) async {
    if (await confirmJobCancel(context)) {
      await controller.cancelJob(jobId);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final jobs = ref.watch(adminJobsControllerProvider);
    final controller = ref.read(adminJobsControllerProvider.notifier);

    return PollingVisibility(
      subject: 'jobs',
      onVisibility: (visible) => controller.setVisible(visible: visible),
      child: AdminScaffold(
        title: l10n.adminJobsTitle,
        onBack: onBack,
        action: SewlectIconButton.glass(
          icon: SewlectIconName.plus,
          semanticLabel: l10n.adminJobNew,
          onPressed: () => unawaited(_start(context)),
        ),
        child: switch (jobs) {
          AsyncValue(:final value?) when value.jobs.isEmpty => Center(
            child: Text(l10n.adminJobsEmpty, style: theme.text.bodyMuted),
          ),
          AsyncValue(:final value?) => AdminScroll(
            onRefresh: controller.refresh,
            children: _items(context, value, controller),
          ),
          AsyncValue(:final error?) => Center(
            child: Padding(
              padding: EdgeInsets.all(spacing.screenGutter),
              child: FailureErrorState(
                error: error,
                retrying: jobs.isLoading,
                onRetry: () => ref.invalidate(adminJobsControllerProvider),
              ),
            ),
          ),
          _ => Center(
            child: Padding(
              padding: EdgeInsets.all(spacing.screenGutter),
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

  List<Widget> _items(
    BuildContext context,
    AdminJobsState state,
    AdminJobsController controller,
  ) {
    final theme = context.sewlect;
    final l10n = context.l10n;
    Widget heading(String text) => Semantics(
      header: true,
      child: Text(text, style: theme.text.titleSmall),
    );
    final active = state.active;
    final history = state.history;
    return [
      if (active.isNotEmpty) heading(l10n.adminJobsActive),
      for (final job in active)
        JobCard(job: job, onOpen: () => onOpenJob(job.id)),
      if (history.isNotEmpty) heading(l10n.adminJobsHistory),
      for (final job in history)
        JobCard(
          job: job,
          onOpen: () => onOpenJob(job.id),
          resuming: controller.isActing(job.id),
          onResume: () => unawaited(controller.resumeJob(job.id)),
          onCancel: () => unawaited(_cancel(context, controller, job.id)),
        ),
      if (state.loadMoreFailure case final failure?)
        SewlectNotice(message: failure.userMessage(l10n)),
      if (state.hasMore)
        SewlectButton.secondary(
          label: l10n.adminLoadMore,
          busy: state.loadingMore,
          busyLabel: l10n.adminLoading,
          expand: true,
          onPressed: state.loadingMore
              ? null
              : () => unawaited(controller.loadMore()),
        ),
    ];
  }
}
