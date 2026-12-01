import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/profile/domain/enums/sex.dart';
import 'package:sewlect/features/profile/domain/models/style_tag.dart';

part 'user_profile.freezed.dart';

@freezed
abstract class UserProfile with _$UserProfile {
  const factory({
    required List<StyleTag> styleTags,
    String? displayName,
    DateTime? birthDate,
    Sex? sex,
    double? heightCm,
    double? weightKg,
    double? footLengthCm,
    double? averageBudgetPerOutfit,
    String? currency,
  }) = _UserProfile;
}
