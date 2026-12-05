import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/profile/domain/enums/clearable_profile_field.dart';
import 'package:sewlect/features/profile/domain/enums/measurement_kind.dart';
import 'package:sewlect/features/profile/domain/enums/profile_section.dart';
import 'package:sewlect/features/profile/domain/models/birth_date.dart';
import 'package:sewlect/features/profile/domain/models/body_measurement.dart';
import 'package:sewlect/features/profile/domain/models/budget_scale.dart';
import 'package:sewlect/features/profile/domain/models/display_name.dart';
import 'package:sewlect/features/profile/domain/models/profile_changes.dart';
import 'package:sewlect/features/profile/domain/models/user_profile.dart';

part 'profile_draft.freezed.dart';

@freezed
sealed class ProfileDraft with _$ProfileDraft {
  const factory details({required String name, required String birthDate}) =
      DetailsDraft;

  const factory measurements({
    required String height,
    required String weight,
    required String footLength,
  }) = MeasurementsDraft;

  const factory budget({required int index}) = BudgetDraft;

  const factory styles({required Set<String> picked}) = StylesDraft;

  factory of(ProfileSection section, UserProfile profile) => switch (section) {
    ProfileSection.details => ProfileDraft.details(
      name: profile.displayName ?? '',
      birthDate: switch (profile.birthDate) {
        final date? => BirthDate.format(date),
        null => '',
      },
    ),
    ProfileSection.measurements => ProfileDraft.measurements(
      height: BodyMeasurement.format(profile.heightCm),
      weight: BodyMeasurement.format(profile.weightKg),
      footLength: BodyMeasurement.format(profile.footLengthCm),
    ),
    ProfileSection.budget => ProfileDraft.budget(
      index: BudgetScale.indexOf(profile.averageBudgetPerOutfit),
    ),
    ProfileSection.styles => ProfileDraft.styles(
      picked: {for (final tag in profile.styleTags) tag.id},
    ),
  };

  const new _();

  bool get isValid => switch (this) {
    DetailsDraft(:final name, :final birthDate) =>
      DisplayName.validate(name) == null &&
          (birthDate.trim().isEmpty || BirthDate.validate(birthDate) == null),
    MeasurementsDraft(:final height, :final weight, :final footLength) =>
      BodyMeasurement.validateOptional(height, MeasurementKind.height) ==
              null &&
          BodyMeasurement.validateOptional(weight, MeasurementKind.weight) ==
              null &&
          BodyMeasurement.validateOptional(
                footLength,
                MeasurementKind.footLength,
              ) ==
              null,
    BudgetDraft() => true,
    StylesDraft(:final picked) => picked.isNotEmpty,
  };

  bool differsFrom(ProfileDraft saved) => switch ((this, saved)) {
    (final DetailsDraft draft, final DetailsDraft other) =>
      draft.name.trim() != other.name.trim() ||
          draft.birthDate.trim() != other.birthDate.trim(),
    (final MeasurementsDraft draft, final MeasurementsDraft other) =>
      !_sameMeasurement(draft.height, other.height) ||
          !_sameMeasurement(draft.weight, other.weight) ||
          !_sameMeasurement(draft.footLength, other.footLength),
    (final BudgetDraft draft, final BudgetDraft other) =>
      draft.index != other.index,
    (final StylesDraft draft, final StylesDraft other) =>
      draft.picked.length != other.picked.length ||
          !draft.picked.containsAll(other.picked),
    _ => true,
  };

  ProfileChanges changesFrom(UserProfile profile) => switch (this) {
    DetailsDraft(:final name, :final birthDate) => _detailsChanges(
      profile,
      name: name.trim(),
      birthDate: birthDate.trim(),
    ),
    MeasurementsDraft(:final height, :final weight, :final footLength) =>
      _measurementChanges(
        profile,
        height: height,
        weight: weight,
        footLength: footLength,
      ),
    BudgetDraft(:final index) => switch (BudgetScale.valueAt(index)) {
      final amount? => ProfileChanges(
        averageBudgetPerOutfit: amount.toDouble(),
        currency: BudgetScale.currency,
      ),
      null => ProfileChanges(
        clear: {
          if (profile.averageBudgetPerOutfit != null)
            ClearableProfileField.averageBudgetPerOutfit,
        },
      ),
    },
    StylesDraft() => const ProfileChanges(),
  };

  static bool _sameMeasurement(String first, String second) {
    Object normalized(String input) {
      final text = input.trim();
      return double.tryParse(text.replaceAll(',', '.')) ?? text;
    }

    return normalized(first) == normalized(second);
  }

  static ProfileChanges _detailsChanges(
    UserProfile profile, {
    required String name,
    required String birthDate,
  }) {
    final date = birthDate.isEmpty ? null : BirthDate(birthDate).value;
    final storedDate = profile.birthDate;
    final dateChanged =
        date != null &&
        (storedDate == null ||
            BirthDate.format(date) != BirthDate.format(storedDate));
    return ProfileChanges(
      displayName: name == profile.displayName ? null : DisplayName(name).value,
      birthDate: dateChanged ? date : null,
      clear: {
        if (date == null && storedDate != null) ClearableProfileField.birthDate,
      },
    );
  }

  static ProfileChanges _measurementChanges(
    UserProfile profile, {
    required String height,
    required String weight,
    required String footLength,
  }) {
    final clear = <ClearableProfileField>{};

    double? changed(
      String input,
      MeasurementKind kind,
      double? stored,
      ClearableProfileField field,
    ) {
      final value = BodyMeasurement.parseOptional(input, kind);
      if (value == null && stored != null) {
        clear.add(field);
      }
      return value == stored ? null : value;
    }

    return ProfileChanges(
      heightCm: changed(
        height,
        MeasurementKind.height,
        profile.heightCm,
        ClearableProfileField.heightCm,
      ),
      weightKg: changed(
        weight,
        MeasurementKind.weight,
        profile.weightKg,
        ClearableProfileField.weightKg,
      ),
      footLengthCm: changed(
        footLength,
        MeasurementKind.footLength,
        profile.footLengthCm,
        ClearableProfileField.footLengthCm,
      ),
      clear: clear,
    );
  }
}
