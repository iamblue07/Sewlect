import 'package:sewlect/features/profile/domain/enums/birth_date_issue.dart';
import 'package:sewlect/features/profile/domain/enums/display_name_issue.dart';
import 'package:sewlect/features/profile/domain/enums/measurement_issue.dart';
import 'package:sewlect/features/profile/domain/enums/measurement_kind.dart';
import 'package:sewlect/features/profile/domain/models/display_name.dart';
import 'package:sewlect/l10n/app_localizations.dart';

extension DisplayNameIssueText on DisplayNameIssue {
  String text(AppLocalizations l10n) => switch (this) {
    DisplayNameIssue.empty => l10n.onboardingNameEmpty,
    DisplayNameIssue.tooLong => l10n.onboardingNameTooLong(
      DisplayName.maxLength,
    ),
  };
}

extension BirthDateIssueText on BirthDateIssue {
  String text(AppLocalizations l10n) => switch (this) {
    BirthDateIssue.empty => l10n.onboardingBirthDateEmpty,
    BirthDateIssue.invalidFormat => l10n.onboardingBirthDateInvalid,
    BirthDateIssue.impossibleDate => l10n.onboardingBirthDateImpossible,
    BirthDateIssue.notInPast => l10n.onboardingBirthDateNotInPast,
  };
}

extension MeasurementIssueText on MeasurementIssue {
  String text(AppLocalizations l10n, MeasurementKind kind) => switch (this) {
    MeasurementIssue.invalidNumber => l10n.onboardingMeasurementInvalid,
    MeasurementIssue.tooPrecise => l10n.onboardingMeasurementTooPrecise,
    MeasurementIssue.outOfRange => l10n.onboardingMeasurementOutOfRange(
      kind.max.round(),
    ),
  };
}
