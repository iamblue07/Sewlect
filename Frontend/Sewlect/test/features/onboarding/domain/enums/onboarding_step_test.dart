import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/features/onboarding/onboarding.dart';
import 'package:sewlect/features/profile/profile.dart';

void main() {
  test('the start step for each combination of flags', () {
    for (final profile in [false, true]) {
      for (final photo in [false, true]) {
        for (final styles in [false, true]) {
          final state = OnboardingState(
            profileComplete: profile,
            frontPhotoUploaded: photo,
            stylesChosen: styles,
          );
          final expected = !profile || !photo
              ? OnboardingStep.profile
              : (styles ? null : OnboardingStep.style);

          expect(
            OnboardingStep.startFor(state),
            expected,
            reason: '$profile/$photo/$styles',
          );
        }
      }
    }
  });

  test('the forward order is profile, then style', () {
    expect(OnboardingStep.profile.next, OnboardingStep.style);
    expect(OnboardingStep.style.next, isNull);
    expect(OnboardingStep.style.previous, OnboardingStep.profile);
    expect(OnboardingStep.profile.previous, isNull);
  });
}
