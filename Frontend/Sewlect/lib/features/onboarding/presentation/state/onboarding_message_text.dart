import 'package:sewlect/features/onboarding/presentation/state/onboarding_message.dart';
import 'package:sewlect/features/profile/profile.dart';
import 'package:sewlect/l10n/app_localizations.dart';

extension OnboardingMessageText on OnboardingMessage {
  String text(AppLocalizations l10n) => switch (this) {
    OnboardingDisplayNameMessage(:final issue) => issue.text(l10n),
    OnboardingBirthDateMessage(:final issue) => issue.text(l10n),
    OnboardingMeasurementMessage(:final issue, :final kind) => issue.text(
      l10n,
      kind,
    ),
    OnboardingStylesRequiredMessage() => l10n.onboardingStylesRequired,
    OnboardingCheckDetailsMessage() => l10n.failureValidation,
    OnboardingServerMessage(:final text) => text,
  };
}
