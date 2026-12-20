import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/join_parts.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/admin/domain/enums/admin_section.dart';
import 'package:sewlect/features/admin/domain/models/admin_overview.dart';
import 'package:sewlect/features/admin/presentation/state/admin_labels.dart';
import 'package:sewlect/features/admin/presentation/state/section_status.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

/// The system's health on one quiet line.
class HealthLine extends StatelessWidget {
  const new({required this.health, super.key});

  final SystemHealth health;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final l10n = context.l10n;
    final format = NumberFormat.decimalPattern(l10n.localeName);
    return Text(
      joinParts(l10n, [
        if (health.databaseSizeBytes case final bytes?)
          l10n.adminHealthDatabase(
            format.format((bytes / (1024 * 1024)).round()),
          ),
        if (health.redisUp)
          l10n.adminHealthRedisUp
        else
          l10n.adminHealthRedisDown,
      ]),
      style: health.redisUp
          ? theme.text.labelMuted
          : theme.text.labelStrong.copyWith(color: theme.colors.error),
      textAlign: TextAlign.center,
    );
  }
}

/// One chip per section. Each shows its state as a dot; the section in view is
/// the selected one.
class SectionChips extends StatelessWidget {
  const new({
    required this.current,
    required this.statuses,
    required this.onSelected,
    super.key,
  });

  final AdminSection current;
  final Map<AdminSection, SectionStatus> statuses;
  final ValueChanged<AdminSection> onSelected;

  static const _dot = 8.0;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: spacing.screenGutter),
      child: Row(
        children: [
          for (final section in AdminSection.values) ...[
            if (section.index > 0) SizedBox(width: spacing.s8),
            MergeSemantics(
              child: Semantics(
                value: l10n.sectionStatusLabel(statuses[section]!),
                child: Stack(
                  alignment: Alignment.topRight,
                  children: [
                    SewlectChip.selectable(
                      key: ValueKey('section-chip-${section.name}'),
                      label: l10n.sectionChip(section),
                      selected: section == current,
                      onChanged: (_) => onSelected(section),
                    ),
                    IgnorePointer(
                      child: DecoratedBox(
                        key: ValueKey('section-dot-${section.name}'),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: switch (statuses[section]!) {
                            SectionRunning() => theme.colors.cyanLight,
                            SectionNeedsAttention() ||
                            SectionUnavailable() => theme.colors.error,
                            SectionIdle() => theme.colors.mist,
                          },
                        ),
                        child: const SizedBox.square(dimension: _dot),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
