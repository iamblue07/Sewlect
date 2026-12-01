import 'package:sewlect/features/onboarding/presentation/state/onboarding_message.dart';
import 'package:sewlect/features/profile/profile.dart';
import 'package:sewlect/l10n/app_localizations.dart';

extension OnboardingMessageText on OnboardingMessage {
  String text(AppLocalizations l10n) => switch (this) {
    OnboardingDisplayNameMessage(issue: DisplayNameIssue.empty) =>
      l10n.onboardingNameEmpty,
    OnboardingDisplayNameMessage(issue: DisplayNameIssue.tooLong) =>
      l10n.onboardingNameTooLong(DisplayName.maxLength),
    OnboardingBirthDateMessage(issue: BirthDateIssue.empty) =>
      l10n.onboardingBirthDateEmpty,
    OnboardingBirthDateMessage(issue: BirthDateIssue.invalidFormat) =>
      l10n.onboardingBirthDateInvalid,
    OnboardingBirthDateMessage(issue: BirthDateIssue.impossibleDate) =>
      l10n.onboardingBirthDateImpossible,
    OnboardingBirthDateMessage(issue: BirthDateIssue.notInPast) =>
      l10n.onboardingBirthDateNotInPast,
    OnboardingMeasurementMessage(issue: MeasurementIssue.invalidNumber) =>
      l10n.onboardingMeasurementInvalid,
    OnboardingMeasurementMessage(issue: MeasurementIssue.tooPrecise) =>
      l10n.onboardingMeasurementTooPrecise,
    OnboardingMeasurementMessage(
      issue: MeasurementIssue.outOfRange,
      :final kind,
    ) =>
      l10n.onboardingMeasurementOutOfRange(kind.max.round()),
    OnboardingStylesRequiredMessage() => l10n.onboardingStylesRequired,
    OnboardingCheckDetailsMessage() => l10n.failureValidation,
    OnboardingServerMessage(:final text) => text,
  };
}
