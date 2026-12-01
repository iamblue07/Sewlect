// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_state.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OnboardingState _$OnboardingStateFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'profileComplete',
      'stylesChosen',
      'frontPhotoUploaded',
    ],
    disallowNullValues: const [
      'profileComplete',
      'stylesChosen',
      'frontPhotoUploaded',
    ],
  );
  return OnboardingState(
    profileComplete: json['profileComplete'] as bool,
    stylesChosen: json['stylesChosen'] as bool,
    frontPhotoUploaded: json['frontPhotoUploaded'] as bool,
    additionalProperties:
        OnboardingState._extras(json, 'additionalProperties') == null
        ? const {}
        : OnboardingState._readExtras(
            OnboardingState._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$OnboardingStateToJson(OnboardingState instance) =>
    <String, dynamic>{
      'profileComplete': instance.profileComplete,
      'stylesChosen': instance.stylesChosen,
      'frontPhotoUploaded': instance.frontPhotoUploaded,
    };
