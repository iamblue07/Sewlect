import 'package:sewlect/features/profile/data/mappers/style_tag_mapper.dart';
import 'package:sewlect/features/profile/domain/enums/clearable_profile_field.dart';
import 'package:sewlect/features/profile/domain/enums/sex.dart';
import 'package:sewlect/features/profile/domain/models/profile_changes.dart';
import 'package:sewlect/features/profile/domain/models/season_update.dart';
import 'package:sewlect/features/profile/domain/models/user_profile.dart';
import 'package:sewlect_api/sewlect_api.dart' as api;

extension ProfileMapper on api.UserProfileResponse {
  UserProfile toDomain() => UserProfile(
    displayName: displayName,
    birthDate: switch (birthDate) {
      final text? => _parseDate(text),
      null => null,
    },
    sex: switch (sex) {
      api.UserProfileResponseSexKnown(:final value) => switch (value) {
        api.UserProfileResponseSexValue.female => Sex.female,
        api.UserProfileResponseSexValue.male => Sex.male,
        api.UserProfileResponseSexValue.other => Sex.other,
      },
      api.UserProfileResponseSexUnknown() || null => null,
    },
    heightCm: heightCm?.toDouble(),
    weightKg: weightKg?.toDouble(),
    footLengthCm: footLengthCm?.toDouble(),
    averageBudgetPerOutfit: averageBudgetPerOutfit?.toDouble(),
    currency: currency,
    styleTags: [for (final tag in styleTags) tag.toDomain()],
    matchCurrentSeason: matchCurrentSeason,
  );

  SeasonUpdate toSeasonUpdate() =>
      SeasonUpdate(profile: toDomain(), feedCleared: feedCleared ?? false);

  static DateTime _parseDate(String text) {
    final date = DateTime.parse(text);
    return DateTime.utc(date.year, date.month, date.day);
  }
}

extension ProfileChangesMapper on ProfileChanges {
  api.UserProfileUpdateRequest toRequest() => api.UserProfileUpdateRequest(
    displayName: displayName,
    birthDate: switch (birthDate) {
      final date? => _formatDate(date),
      null => null,
    },
    sex: switch (sex) {
      Sex.female => api.UserProfileUpdateRequestSex.female,
      Sex.male => api.UserProfileUpdateRequestSex.male,
      Sex.other => api.UserProfileUpdateRequestSex.other,
      null => null,
    },
    heightCm: heightCm,
    weightKg: weightKg,
    footLengthCm: footLengthCm,
    averageBudgetPerOutfit: averageBudgetPerOutfit,
    currency: currency,
    clear: clear.isEmpty
        ? null
        : [for (final field in clear) _clearItem(field)],
  );

  static api.UserProfileUpdateRequestClearItem _clearItem(
    ClearableProfileField field,
  ) => switch (field) {
    ClearableProfileField.averageBudgetPerOutfit =>
      api.UserProfileUpdateRequestClearItem.averageBudgetPerOutfit,
    ClearableProfileField.heightCm =>
      api.UserProfileUpdateRequestClearItem.heightCm,
    ClearableProfileField.weightKg =>
      api.UserProfileUpdateRequestClearItem.weightKg,
    ClearableProfileField.footLengthCm =>
      api.UserProfileUpdateRequestClearItem.footLengthCm,
    ClearableProfileField.birthDate =>
      api.UserProfileUpdateRequestClearItem.birthDate,
  };

  static String _formatDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
