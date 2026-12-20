import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/join_parts.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_status.dart';
import 'package:sewlect/features/admin/domain/enums/audit_verdict.dart';
import 'package:sewlect/features/admin/domain/models/admin_job.dart';
import 'package:sewlect/features/admin/presentation/state/admin_labels.dart';
import 'package:sewlect/features/admin/presentation/widgets/job_icon.dart';
import 'package:sewlect/l10n/app_localizations.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

/// A running job inside its section: what it is, how far along, how fast, and
/// why it stopped if it did. Tapping it opens the job.
class JobCard extends StatelessWidget {
  const new({
    required this.job,
    required this.onOpen,
    this.onCancel,
    this.onResume,
    this.cancelling = false,
    this.resuming = false,
    this.mainResume = true,
    super.key,
  });

  final AdminJob job;
  final VoidCallback onOpen;

  /// Shown for a job that can still be cancelled.
  final VoidCallback? onCancel;

  /// Shown, as the main action, for a job that stopped before its end.
  final VoidCallback? onResume;
  final bool cancelling;
  final bool resuming;

  /// False when the surrounding section already has its main button.
  final bool mainResume;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final cancel = onCancel;
    final resume = onResume;
    final busy = cancelling || resuming;

    return Stitched(
      radius: theme.radii.smallTile,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: onOpen,
        child: Padding(
          padding: EdgeInsets.all(spacing.s12),
          child: _content(context, cancel, resume, busy),
        ),
      ),
    );
  }

  Widget _content(
    BuildContext context,
    VoidCallback? cancel,
    VoidCallback? resume,
    bool busy,
  ) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SewlectPressable(
          onPressed: onOpen,
          outline: RoundedRectOutline(theme.radii.smallTile),
          label: l10n.jobKindLabel(job.kind),
          child: Row(
            children: [
              JobIcon(kind: job.kind),
              SizedBox(width: spacing.s12),
              Expanded(
                child: Text(
                  l10n.jobKindLabel(job.kind),
                  style: theme.text.titleSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: spacing.s8),
              SewlectChip.display(
                label: l10n.jobStatusLabel(job.status),
                selected: job.status.active,
              ),
            ],
          ),
        ),
        SizedBox(height: spacing.s12),
        if (job.status.active)
          TapeProgress(
            value: job.progress,
            caption: JobCaptions.progress(l10n, job),
            semanticLabel: l10n.adminJobProgressLabel,
            holding: job.status == AdminJobStatus.running,
          )
        else
          Text(JobCaptions.progress(l10n, job), style: theme.text.labelStrong),
        if (JobCaptions.pace(l10n, job) case final pace?) ...[
          SizedBox(height: spacing.s4),
          Text(pace, style: theme.text.labelMuted, textAlign: TextAlign.center),
        ],
        if (JobCaptions.when(l10n, job) case final times?) ...[
          SizedBox(height: spacing.s4),
          Text(times, style: theme.text.labelMuted),
        ],
        if (job.status == AdminJobStatus.failed ||
            job.status == AdminJobStatus.interrupted)
          if (job.errorMessage case final message?)
            Text(
              message,
              style: theme.text.label.copyWith(color: theme.colors.error),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
        if (_verdicts(l10n, job) case final chips when chips.isNotEmpty) ...[
          SizedBox(height: spacing.s8),
          Wrap(spacing: spacing.s8, runSpacing: spacing.s4, children: chips),
        ],
        if (resume != null && job.status.canResume) ...[
          SizedBox(height: spacing.s12),
          (mainResume ? SewlectButton.primary : SewlectButton.secondary)(
            label: l10n.adminJobResume,
            size: SewlectButtonSize.compact,
            hapticAction: SewlectHapticAction.apply,
            busy: resuming,
            busyLabel: l10n.adminJobResuming,
            expand: true,
            onPressed: busy ? null : resume,
          ),
        ],
        if (cancel != null && job.status.canCancel) ...[
          SizedBox(height: spacing.s12),
          SewlectButton.secondary(
            label: l10n.adminJobCancel,
            size: SewlectButtonSize.compact,
            busy: cancelling,
            busyLabel: l10n.adminJobCancelling,
            expand: true,
            onPressed: busy ? null : cancel,
          ),
        ],
      ],
    );
  }

  static List<Widget> _verdicts(AppLocalizations l10n, AdminJob job) => [
    for (final verdict in [
      AuditVerdict.fix,
      AuditVerdict.review,
      AuditVerdict.retire,
      AuditVerdict.ok,
    ])
      if ((job.summary[verdict.wire] ?? 0) > 0)
        SewlectChip.display(
          label: l10n.adminVerdictCount(
            l10n.verdictLabel(verdict),
            job.summary[verdict.wire]!,
          ),
        ),
  ];
}

/// The lines under a job's progress.
abstract final class JobCaptions {
  static String progress(AppLocalizations l10n, AdminJob job) {
    final format = NumberFormat.decimalPattern(l10n.localeName);
    final done = l10n.adminJobProgress(
      format.format(job.processed),
      format.format(job.total),
    );
    return joinParts(l10n, [
      done,
      if (job.failed > 0) l10n.adminJobFailedCount(job.failed),
    ]);
  }

  /// Rate and finish time, for a job that is moving.
  static String? pace(AppLocalizations l10n, AdminJob job) {
    if (!job.status.active) {
      return null;
    }
    final rate = job.itemsPerMinute;
    final finish = job.estimatedFinishAt;
    final parts = [
      if (rate != null)
        l10n.adminJobRate(
          NumberFormat.decimalPatternDigits(
            locale: l10n.localeName,
            decimalDigits: rate >= 10 ? 0 : 1,
          ).format(rate),
        ),
      if (finish != null)
        l10n.adminJobEta(DateFormat.Hm().format(finish.toLocal())),
    ];
    return parts.isEmpty ? null : joinParts(l10n, parts);
  }

  /// When a settled job ended. One that was interrupted has no finish time, so
  /// the last sign of progress stands in.
  static DateTime? endedAt(AdminJob job) =>
      job.status.settled ? job.finishedAt ?? job.lastProgressAt : null;

  /// How and when it ended, or when it started.
  static String? when(AppLocalizations l10n, AdminJob job) {
    final format = DateFormat.MMMd().add_Hm();
    String? at(DateTime? time, String Function(String) line) =>
        time == null ? null : line(format.format(time.toLocal()));

    final ended = endedAt(job);
    final end = switch (job.status) {
      AdminJobStatus.interrupted => at(ended, l10n.adminJobStoppedAt),
      AdminJobStatus.failed => at(ended, l10n.adminJobFailedAt),
      AdminJobStatus.succeeded ||
      AdminJobStatus.cancelled => at(ended, l10n.adminJobFinishedAt),
      _ => null,
    };
    return end ?? at(job.startedAt, l10n.adminJobStartedAt);
  }
}
