import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/profile/domain/enums/sex.dart';
import 'package:sewlect/l10n/app_localizations.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class CatalogPicker extends StatelessWidget {
  const new({
    required this.selected,
    required this.locked,
    required this.missing,
    required this.onChanged,
    super.key,
  });

  final Sex? selected;
  final bool locked;
  final bool missing;
  final ValueChanged<Sex>? onChanged;

  static String labelOf(Sex sex, AppLocalizations l10n) => switch (sex) {
    Sex.female => l10n.onboardingSexFemale,
    Sex.male => l10n.onboardingSexMale,
    Sex.other => l10n.onboardingSexOther,
  };

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final selected = this.selected;
    final onChanged = this.onChanged;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.onboardingCatalogHeading, style: theme.text.labelStrong),
        SizedBox(height: spacing.s4),
        Text(l10n.onboardingCatalogExplanation, style: theme.text.bodyMuted),
        SizedBox(height: spacing.s8),
        if (locked && selected != null)
          Row(
            children: [
              SewlectChip.selectable(
                label: labelOf(selected, l10n),
                selected: true,
                onChanged: null,
              ),
              SizedBox(width: spacing.s8),
              SewlectIcon(
                SewlectIconName.lock,
                size: theme.icon.inlineSize,
                color: theme.colors.muted,
                semanticLabel: l10n.onboardingLocked,
              ),
            ],
          )
        else ...[
          Wrap(
            spacing: spacing.s4,
            children: [
              for (final sex in Sex.values)
                SewlectChip.selectable(
                  label: labelOf(sex, l10n),
                  selected: sex == selected,
                  onChanged: onChanged == null ? null : (_) => onChanged(sex),
                ),
            ],
          ),
          SizedBox(height: spacing.s8),
          SewlectNotice(
            message: missing
                ? l10n.onboardingCatalogRequired
                : l10n.onboardingCatalogWriteOnce,
          ),
        ],
      ],
    );
  }
}
