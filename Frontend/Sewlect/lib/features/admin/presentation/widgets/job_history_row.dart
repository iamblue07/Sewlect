import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/join_parts.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/admin/domain/models/admin_job.dart';
import 'package:sewlect/features/admin/presentation/state/admin_labels.dart';
import 'package:sewlect/features/admin/presentation/widgets/job_card.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

/// A job in a history, compact: type, status, counts and time, then why it
/// stopped and the way to carry on.
class JobHistoryRow extends StatelessWidget {
  const new({
    required this.job,
    required this.onOpen,
    required this.onResume,
    this.resuming = false,
    super.key,
  });

  final AdminJob job;
  final VoidCallback onOpen;
  final VoidCallback onResume;
  final bool resuming;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final stopped = job.status.canResume;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: spacing.s8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SewlectPressable(
            onPressed: onOpen,
            outline: RoundedRectOutline(theme.radii.smallTile),
            label: [
              l10n.jobKindLabel(job.kind),
              l10n.jobStatusLabel(job.status),
              JobCaptions.progress(l10n, job),
              ?JobCaptions.when(l10n, job),
            ].join(', '),
            child: ExcludeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.jobKindLabel(job.kind),
                          style: theme.text.labelStrong,
                          maxLines: 1,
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
                  Text(
                    joinParts(l10n, [
                      JobCaptions.progress(l10n, job),
                      JobCaptions.when(l10n, job),
                    ]),
                    style: theme.text.labelMuted,
                  ),
                ],
              ),
            ),
          ),
          if (stopped) ...[
            SizedBox(height: spacing.s4),
            if (job.errorMessage case final message?) ...[
              Text(
                message,
                style: theme.text.label.copyWith(color: theme.colors.error),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: spacing.s4),
            ],
            Align(
              alignment: Alignment.centerRight,
              child: SewlectButton.secondary(
                label: l10n.adminJobResume,
                size: SewlectButtonSize.compact,
                hapticAction: SewlectHapticAction.apply,
                busy: resuming,
                busyLabel: l10n.adminJobResuming,
                onPressed: resuming ? null : onResume,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
