import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/profile/profile.dart';

part 'onboarding_message.freezed.dart';

@freezed
sealed class OnboardingMessage with _$OnboardingMessage {
  const factory displayName(DisplayNameIssue issue) =
      OnboardingDisplayNameMessage;

  const factory birthDate(BirthDateIssue issue) = OnboardingBirthDateMessage;

  const factory measurement(MeasurementIssue issue, MeasurementKind kind) =
      OnboardingMeasurementMessage;

  const factory stylesRequired() = OnboardingStylesRequiredMessage;

  const factory checkDetails() = OnboardingCheckDetailsMessage;

  const factory server(String text) = OnboardingServerMessage;
}
