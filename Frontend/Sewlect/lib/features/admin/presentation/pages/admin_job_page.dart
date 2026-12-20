import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/failure_error_state.dart';
import 'package:sewlect/core/l10n/join_parts.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/core/polling/polling_visibility.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_kind.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_status.dart';
import 'package:sewlect/features/admin/domain/enums/audit_verdict.dart';
import 'package:sewlect/features/admin/domain/models/admin_job.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_job_controller.dart';
import 'package:sewlect/features/admin/presentation/state/admin_labels.dart';
import 'package:sewlect/features/admin/presentation/state/job_summaries.dart';
import 'package:sewlect/features/admin/presentation/widgets/admin_confirm.dart';
import 'package:sewlect/features/admin/presentation/widgets/admin_scaffold.dart';
import 'package:sewlect/features/admin/presentation/widgets/job_card.dart';
import 'package:sewlect/features/admin/presentation/widgets/job_icon.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class AdminJobPage extends ConsumerWidget {
  const new({required this.jobId, required this.onBack, super.key});

  final String jobId;
  final VoidCallback onBack;

  Future<void> _cancel(
    BuildContext context,
    AdminJobController controller,
  ) async {
    if (await confirmJobCancel(context)) {
      await controller.cancel();
    }
  }

  Future<void> _resume(
    BuildContext context,
    AdminJobController controller,
    AdminJob job,
  ) async {
    if (await confirmJobResume(context, job.kind)) {
      await controller.resume();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final provider = adminJobControllerProvider(jobId);
    final job = ref.watch(provider);
    final controller = ref.read(provider.notifier);

    return PollingVisibility(
      subject: jobId,
      onVisibility: (visible) => controller.setVisible(visible: visible),
      child: AdminScaffold(
        title: job.value == null
            ? l10n.adminJobTitle
            : l10n.jobKindLabel(job.value!.job.kind),
        onBack: onBack,
        child: switch (job) {
          AsyncValue(:final value?) => AdminScroll(
            onRefresh: controller.refresh,
            children: _sections(context, value.job, value.acting, controller),
          ),
          AsyncValue(:final error?) => Center(
            child: Padding(
              padding: EdgeInsets.all(context.sewlect.spacing.screenGutter),
              child: FailureErrorState(
                error: error,
                retrying: job.isLoading,
                onRetry: () => ref.invalidate(provider),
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

  List<Widget> _sections(
    BuildContext context,
    AdminJob job,
    bool acting,
    AdminJobController controller,
  ) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final when = DateFormat.MMMd().add_Hms();

    return [
      SewlectSectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                JobIcon(kind: job.kind),
                SizedBox(width: spacing.s12),
                Expanded(
                  child: Text(
                    l10n.jobKindLabel(job.kind),
                    style: theme.text.titleSmall,
                  ),
                ),
                SewlectChip.display(
                  label: l10n.jobStatusLabel(job.status),
                  selected: job.status.active,
                ),
              ],
            ),
            SizedBox(height: spacing.s16),
            if (job.status.active)
              TapeProgress(
                value: job.progress,
                caption: JobCaptions.progress(l10n, job),
                semanticLabel: l10n.adminJobProgressLabel,
                holding: job.status == AdminJobStatus.running,
              )
            else
              Text(
                JobCaptions.progress(l10n, job),
                style: theme.text.tapeValue,
                textAlign: TextAlign.center,
              ),
            if (job.kind == AdminJobKind.auditBulkRetire) ...[
              SizedBox(height: spacing.s8),
              Text(
                l10n.adminBulkRetireSummary(
                  job.summary['retired'] ?? 0,
                  job.summary['skipped'] ?? 0,
                ),
                style: theme.text.labelStrong,
                textAlign: TextAlign.center,
              ),
            ],
            if (job.kind == AdminJobKind.auditPinRepair) ...[
              SizedBox(height: spacing.s8),
              Text(
                JobSummaries.pinRepair(l10n, job),
                style: theme.text.labelStrong,
                textAlign: TextAlign.center,
              ),
            ],
            if (job.kind == AdminJobKind.wearProfile) ...[
              SizedBox(height: spacing.s8),
              Text(
                JobSummaries.wearProfile(l10n, job),
                style: theme.text.labelStrong,
                textAlign: TextAlign.center,
              ),
              for (final line in JobSummaries.wearSources(l10n, job)) ...[
                SizedBox(height: spacing.s4),
                Text(
                  line,
                  style: theme.text.labelMuted,
                  textAlign: TextAlign.center,
                ),
              ],
            ],
            if (JobCaptions.pace(l10n, job) case final pace?) ...[
              SizedBox(height: spacing.s8),
              Text(
                pace,
                style: theme.text.labelMuted,
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
      if (job.errorMessage case final message?)
        Semantics(
          liveRegion: true,
          child: SewlectSectionCard(
            child: Text(
              message,
              style: theme.text.body.copyWith(color: theme.colors.error),
            ),
          ),
        ),
      if (job.status.canCancel || job.status.canResume)
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (job.status.canResume)
              SewlectButton.primary(
                label: l10n.adminJobResume,
                hapticAction: SewlectHapticAction.apply,
                busy: acting,
                busyLabel: l10n.adminJobResuming,
                expand: true,
                onPressed: acting
                    ? null
                    : () => unawaited(_resume(context, controller, job)),
              ),
            if (job.status.canResume && job.status.canCancel)
              SizedBox(height: spacing.s8),
            if (job.status.canCancel)
              SewlectButton.secondary(
                label: l10n.adminJobCancel,
                busy: acting,
                busyLabel: l10n.adminJobCancelling,
                expand: true,
                onPressed: acting
                    ? null
                    : () => unawaited(_cancel(context, controller)),
              ),
          ],
        ),
      SewlectSectionCard(
        title: l10n.adminJobDetails,
        child: Column(
          children: [
            SewlectListRow(
              label: l10n.adminJobAttempt,
              value: '${job.attempt}',
              trailing: SewlectListRowTrailing.none,
            ),
            if (job.startedAt case final started?)
              SewlectListRow(
                label: l10n.adminJobStarted,
                value: when.format(started.toLocal()),
                trailing: SewlectListRowTrailing.none,
              ),
            if (JobCaptions.endedAt(job) case final ended?)
              SewlectListRow(
                label: switch (job.status) {
                  AdminJobStatus.interrupted => l10n.adminJobStopped,
                  AdminJobStatus.failed => l10n.adminJobFailedLabel,
                  _ => l10n.adminJobFinished,
                },
                value: when.format(ended.toLocal()),
                trailing: SewlectListRowTrailing.none,
              ),
            if (job.parameters.model case final model?)
              SewlectListRow(
                label: l10n.adminParamModel,
                value: model,
                trailing: SewlectListRowTrailing.none,
              ),
            if (job.parameters.limit case final limit?)
              SewlectListRow(
                label: l10n.adminParamLimit,
                value: '$limit',
                trailing: SewlectListRowTrailing.none,
              ),
            if (job.parameters.minConfidence case final confidence?)
              SewlectListRow(
                label: l10n.adminParamMinConfidence,
                value: l10n.adminPercent((confidence * 100).round()),
                trailing: SewlectListRowTrailing.none,
              ),
            if (job.parameters.maxScore case final score?)
              SewlectListRow(
                label: l10n.adminParamMaxScore,
                value: l10n.adminAtMostPercent((score * 100).round()),
                trailing: SewlectListRowTrailing.none,
              ),
            for (final (label, count) in JobSummaries.counts(l10n, job))
              SewlectListRow(
                label: label,
                value: '$count',
                trailing: SewlectListRowTrailing.none,
              ),
            for (final verdict in [
              AuditVerdict.fix,
              AuditVerdict.review,
              AuditVerdict.retire,
              AuditVerdict.ok,
            ])
              if ((job.summary[verdict.wire] ?? 0) > 0)
                SewlectListRow(
                  label: l10n.verdictLabel(verdict),
                  value: '${job.summary[verdict.wire]}',
                  trailing: SewlectListRowTrailing.none,
                ),
          ],
        ),
      ),
      if (job.recentErrors.isNotEmpty)
        SewlectSectionCard(
          title: l10n.adminJobErrors,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final error in job.recentErrors)
                Padding(
                  padding: EdgeInsets.only(bottom: spacing.s8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(error.message, style: theme.text.body),
                      Text(
                        joinParts(l10n, [
                          if (error.subjectId case final id?)
                            l10n.adminJobErrorItem(id),
                          when.format(error.occurredAt.toLocal()),
                        ]),
                        style: theme.text.labelMuted,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
    ];
  }
}
