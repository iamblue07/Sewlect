// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile_update_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserProfileUpdateRequest _$UserProfileUpdateRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    disallowNullValues: const [
      'displayName',
      'birthDate',
      'sex',
      'heightCm',
      'weightKg',
      'footLengthCm',
      'averageBudgetPerOutfit',
      'currency',
      'matchCurrentSeason',
      'clear',
    ],
  );
  return UserProfileUpdateRequest(
    displayName: json['displayName'] as String?,
    birthDate: json['birthDate'] as String?,
    sex: UserProfileUpdateRequest._read_sex(json['sex']),
    heightCm: json['heightCm'] as num?,
    weightKg: json['weightKg'] as num?,
    footLengthCm: json['footLengthCm'] as num?,
    averageBudgetPerOutfit: json['averageBudgetPerOutfit'] as num?,
    currency: json['currency'] as String?,
    matchCurrentSeason: json['matchCurrentSeason'] as bool?,
    clear: UserProfileUpdateRequest._read_clear(json['clear']),
    additionalProperties:
        UserProfileUpdateRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : UserProfileUpdateRequest._readExtras(
            UserProfileUpdateRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$UserProfileUpdateRequestToJson(
  UserProfileUpdateRequest instance,
) => <String, dynamic>{
  'displayName': ?instance.displayName,
  'birthDate': ?instance.birthDate,
  'sex': ?UserProfileUpdateRequest._write_sex(instance.sex),
  'heightCm': ?instance.heightCm,
  'weightKg': ?instance.weightKg,
  'footLengthCm': ?instance.footLengthCm,
  'averageBudgetPerOutfit': ?instance.averageBudgetPerOutfit,
  'currency': ?instance.currency,
  'matchCurrentSeason': ?instance.matchCurrentSeason,
  'clear': ?UserProfileUpdateRequest._write_clear(instance.clear),
};
