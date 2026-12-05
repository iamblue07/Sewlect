import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/profile/domain/enums/clearable_profile_field.dart';
import 'package:sewlect/features/profile/domain/enums/sex.dart';

part 'profile_changes.freezed.dart';

@freezed
abstract class ProfileChanges with _$ProfileChanges {
  const factory({
    String? displayName,
    DateTime? birthDate,
    Sex? sex,
    double? heightCm,
    double? weightKg,
    double? footLengthCm,
    double? averageBudgetPerOutfit,
    String? currency,
    @Default(<ClearableProfileField>{}) Set<ClearableProfileField> clear,
  }) = _ProfileChanges;
}
