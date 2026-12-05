import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/onboarding/presentation/state/onboarding_message.dart';
import 'package:sewlect/features/profile/profile.dart';

part 'profile_details_state.freezed.dart';

@freezed
abstract class ProfileDetailsState with _$ProfileDetailsState {
  const factory({
    @Default('') String name,
    @Default('') String birthDate,
    @Default('') String height,
    @Default('') String weight,
    @Default('') String footLength,
    @Default(false) bool submitted,
    AppFailure? failure,
  }) = _ProfileDetailsState;

  factory fromProfile(UserProfile profile) => ProfileDetailsState(
    name: profile.displayName ?? '',
    birthDate: switch (profile.birthDate) {
      final date? => BirthDate.format(date),
      null => '',
    },
    height: BodyMeasurement.format(profile.heightCm),
    weight: BodyMeasurement.format(profile.weightKg),
    footLength: BodyMeasurement.format(profile.footLengthCm),
  );

  const new _();

  static const nameField = 'displayName';
  static const birthDateField = 'birthDate';
  static const heightField = 'heightCm';
  static const weightField = 'weightKg';
  static const footLengthField = 'footLengthCm';
  static const Set<String> _fields = {
    nameField,
    birthDateField,
    heightField,
    weightField,
    footLengthField,
  };

  bool get isValid =>
      DisplayName.validate(name) == null &&
      BirthDate.validate(birthDate) == null &&
      BodyMeasurement.validateOptional(height, MeasurementKind.height) ==
          null &&
      BodyMeasurement.validateOptional(weight, MeasurementKind.weight) ==
          null &&
      BodyMeasurement.validateOptional(
            footLength,
            MeasurementKind.footLength,
          ) ==
          null;

  ProfileChanges toChanges({Sex? sex}) => ProfileChanges(
    displayName: DisplayName(name).value,
    birthDate: BirthDate(birthDate).value,
    sex: sex,
    heightCm: BodyMeasurement.parseOptional(height, MeasurementKind.height),
    weightKg: BodyMeasurement.parseOptional(weight, MeasurementKind.weight),
    footLengthCm: BodyMeasurement.parseOptional(
      footLength,
      MeasurementKind.footLength,
    ),
  );

  OnboardingMessage? get nameMessage =>
      _local(switch (DisplayName.validate(name)) {
        final issue? => OnboardingMessage.displayName(issue),
        null => null,
      }, nameField);

  OnboardingMessage? get birthDateMessage =>
      _local(switch (BirthDate.validate(birthDate)) {
        final issue? => OnboardingMessage.birthDate(issue),
        null => null,
      }, birthDateField);

  OnboardingMessage? get heightMessage =>
      _measurementMessage(height, MeasurementKind.height, heightField);

  OnboardingMessage? get weightMessage =>
      _measurementMessage(weight, MeasurementKind.weight, weightField);

  OnboardingMessage? get footLengthMessage => _measurementMessage(
    footLength,
    MeasurementKind.footLength,
    footLengthField,
  );

  OnboardingMessage? get formMessage {
    if (failure case ValidationFailure(:final fieldErrors)) {
      final remaining = [
        for (final MapEntry(:key, :value) in fieldErrors.entries)
          if (!_fields.contains(key)) value,
      ];
      if (remaining.isNotEmpty) {
        return OnboardingMessage.server(remaining.join('\n'));
      }
      return fieldErrors.isEmpty
          ? const OnboardingMessage.checkDetails()
          : null;
    }
    return null;
  }

  OnboardingMessage? _measurementMessage(
    String input,
    MeasurementKind kind,
    String field,
  ) => _local(switch (BodyMeasurement.validateOptional(input, kind)) {
    final issue? => OnboardingMessage.measurement(issue, kind),
    null => null,
  }, field);

  OnboardingMessage? _local(OnboardingMessage? local, String field) {
    if (submitted && local != null) {
      return local;
    }
    return switch (failure) {
      ValidationFailure(:final fieldErrors) => switch (fieldErrors[field]) {
        final text? => OnboardingMessage.server(text),
        null => null,
      },
      _ => null,
    };
  }
}
