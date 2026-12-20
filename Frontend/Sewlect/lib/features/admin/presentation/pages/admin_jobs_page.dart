import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/app_failure_messages.dart';
import 'package:sewlect/core/error/failure_error_state.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/core/polling/polling_visibility.dart';
import 'package:sewlect/features/admin/domain/enums/admin_section.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_jobs_controller.dart';
import 'package:sewlect/features/admin/presentation/state/admin_jobs_state.dart';
import 'package:sewlect/features/admin/presentation/state/admin_labels.dart';
import 'package:sewlect/features/admin/presentation/widgets/admin_confirm.dart';
import 'package:sewlect/features/admin/presentation/widgets/admin_scaffold.dart';
import 'package:sewlect/features/admin/presentation/widgets/job_history_row.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

/// One section's full history.
class AdminJobsPage extends ConsumerWidget {
  const new({
    required this.section,
    required this.onBack,
    required this.onOpenJob,
    super.key,
  });

  final AdminSection section;
  final VoidCallback onBack;
  final ValueChanged<String> onOpenJob;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final provider = adminJobsControllerProvider(section);
    final jobs = ref.watch(provider);
    final controller = ref.read(provider.notifier);

    return PollingVisibility(
      subject: section,
      onVisibility: (visible) => controller.setVisible(visible: visible),
      child: AdminScaffold(
        title: l10n.sectionName(section),
        onBack: onBack,
        child: switch (jobs) {
          AsyncValue(:final value?) when value.jobs.items.isEmpty => Center(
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
                onRetry: () => ref.invalidate(provider),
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
    final l10n = context.l10n;
    return [
      SewlectSectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, job) in state.jobs.items.indexed) ...[
              if (index > 0) const StitchSeam(),
              JobHistoryRow(
                job: job,
                resuming: controller.isActing(job.id),
                onOpen: () => onOpenJob(job.id),
                onResume: () => unawaited(() async {
                  if (await confirmJobResume(context, job.kind)) {
                    await controller.resumeJob(job.id);
                  }
                }()),
              ),
            ],
          ],
        ),
      ),
      if (state.jobs.loadMoreFailure case final failure?)
        SewlectNotice(message: failure.userMessage(l10n)),
      if (state.jobs.hasMore)
        SewlectButton.secondary(
          label: l10n.adminLoadMore,
          busy: state.jobs.loadingMore,
          busyLabel: l10n.adminLoading,
          expand: true,
          onPressed: state.jobs.loadingMore
              ? null
              : () => unawaited(controller.retryLoadMore()),
        ),
    ];
  }
}
