import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/failure_error_state.dart';
import 'package:sewlect/core/l10n/join_parts.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/profile/domain/enums/profile_section.dart';
import 'package:sewlect/features/profile/domain/models/body_measurement.dart';
import 'package:sewlect/features/profile/domain/models/user_profile.dart';
import 'package:sewlect/features/profile/presentation/controllers/current_profile.dart';
import 'package:sewlect/features/profile/presentation/widgets/catalog_picker.dart';
import 'package:sewlect/features/profile/presentation/widgets/season_row.dart';
import 'package:sewlect/l10n/app_localizations.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

const _shownStyles = 3;

class ProfileDetailsCard extends StatelessWidget {
  const new({required this.onEdit, super.key});

  final ValueChanged<ProfileSection> onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _ProfileCard(
      title: l10n.profileDetailsHeading,
      rows: (profile) {
        final identity = _identity(profile, l10n);
        final measurements = _measurements(profile, l10n);
        return [
          SewlectListRow(
            label: l10n.profileDetailsTitle,
            value: identity ?? l10n.profileNotSet,
            onPressed: () => onEdit(ProfileSection.details),
          ),
          SewlectListRow(
            label: l10n.profileMeasurementsTitle,
            value: measurements ?? l10n.profileNotSet,
            onPressed: () => onEdit(ProfileSection.measurements),
          ),
        ];
      },
    );
  }

  static String? _identity(UserProfile profile, AppLocalizations l10n) {
    final parts = [
      ?profile.displayName,
      if (profile.birthDate case final date?)
        DateFormat('d MMM y').format(date),
    ];
    return parts.isEmpty ? null : joinParts(l10n, parts);
  }

  static String? _measurements(UserProfile profile, AppLocalizations l10n) {
    final parts = [
      if (profile.heightCm case final height?)
        l10n.profileHeightValue(BodyMeasurement.format(height)),
      if (profile.weightKg case final weight?)
        l10n.profileWeightValue(BodyMeasurement.format(weight)),
      if (profile.footLengthCm case final length?)
        l10n.profileFootValue(BodyMeasurement.format(length)),
    ];
    return parts.isEmpty ? null : joinParts(l10n, parts);
  }
}

class ProfilePreferencesCard extends StatefulWidget {
  const new({required this.onEdit, super.key});

  final ValueChanged<ProfileSection> onEdit;

  @override
  State<ProfilePreferencesCard> createState() => _ProfilePreferencesCardState();
}

class _ProfilePreferencesCardState extends State<ProfilePreferencesCard> {
  bool _catalogNoteShown = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _ProfileCard(
      title: l10n.profilePreferencesHeading,
      rows: (profile) => [
        SewlectListRow(
          label: l10n.profileBudgetTitle,
          value: switch (profile.averageBudgetPerOutfit) {
            final budget? => l10n.onboardingEuroAmount(budget.round()),
            null => l10n.onboardingNoLimit,
          },
          onPressed: () => widget.onEdit(ProfileSection.budget),
        ),
        SewlectListRow(
          label: l10n.profileStylesTitle,
          value: _styles(profile, l10n),
          onPressed: () => widget.onEdit(ProfileSection.styles),
        ),
        const SeasonRow(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SewlectListRow(
              label: l10n.onboardingCatalogHeading,
              value: switch (profile.sex) {
                final sex? => CatalogPicker.labelOf(sex, l10n),
                null => l10n.profileNotSet,
              },
              trailing: SewlectListRowTrailing.lock,
              trailingSemanticLabel: l10n.onboardingLocked,
              onPressed: () => setState(() => _catalogNoteShown = true),
            ),
            if (_catalogNoteShown)
              Semantics(
                liveRegion: true,
                child: SewlectNotice(message: l10n.profileCatalogNote),
              ),
          ],
        ),
      ],
    );
  }

  static String _styles(UserProfile profile, AppLocalizations l10n) {
    final names = [for (final tag in profile.styleTags) tag.name];
    if (names.isEmpty) {
      return l10n.profileNotSet;
    }
    return joinParts(l10n, [
      ...names.take(_shownStyles),
      if (names.length > _shownStyles)
        l10n.profileMoreStyles(names.length - _shownStyles),
    ]);
  }
}

class _ProfileCard extends ConsumerWidget {
  const new({required this.title, required this.rows});

  final String title;
  final List<Widget> Function(UserProfile profile) rows;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.sewlect;
    final profile = ref.watch(currentProfileProvider);

    return SewlectSectionCard(
      title: title,
      child: switch (profile) {
        AsyncValue(value: final UserProfile loaded) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, row) in rows(loaded).indexed) ...[
              if (index > 0) const StitchSeam(),
              row,
            ],
          ],
        ),
        AsyncValue(:final error?) => FailureErrorState(
          error: error,
          retrying: profile.isLoading,
          onRetry: () => ref.invalidate(currentProfileProvider),
          compact: true,
        ),
        _ => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SewlectSkeleton.text(style: theme.text.body, lines: 2),
            SizedBox(height: theme.spacing.s16),
            SewlectSkeleton.text(style: theme.text.body, lines: 2),
          ],
        ),
      },
    );
  }
}
