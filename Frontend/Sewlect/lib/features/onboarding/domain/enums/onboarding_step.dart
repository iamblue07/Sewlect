import 'package:sewlect/features/profile/profile.dart';

enum OnboardingStep {
  profile,
  style;

  static OnboardingStep? startFor(OnboardingState state) {
    if (!state.profileComplete || !state.frontPhotoUploaded) {
      return profile;
    }
    return state.stylesChosen ? null : style;
  }

  static bool isNeeded(OnboardingState state) => startFor(state) != null;

  int get number => index + 1;

  OnboardingStep? get next =>
      index + 1 < values.length ? values[index + 1] : null;

  OnboardingStep? get previous => index > 0 ? values[index - 1] : null;
}
