import 'package:freezed_annotation/freezed_annotation.dart';

part 'onboarding_state.freezed.dart';

@freezed
abstract class OnboardingState with _$OnboardingState {
  const factory({
    required bool profileComplete,
    required bool stylesChosen,
    required bool frontPhotoUploaded,
  }) = _OnboardingState;
}
