// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserProfileResponse _$UserProfileResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['styleTags', 'matchCurrentSeason'],
    disallowNullValues: const ['styleTags', 'matchCurrentSeason'],
  );
  return UserProfileResponse(
    displayName: json['displayName'] as String?,
    birthDate: json['birthDate'] as String?,
    sex: UserProfileResponse._read_sex(json['sex']),
    heightCm: json['heightCm'] as num?,
    weightKg: json['weightKg'] as num?,
    footLengthCm: json['footLengthCm'] as num?,
    averageBudgetPerOutfit: json['averageBudgetPerOutfit'] as num?,
    currency: json['currency'] as String?,
    styleTags: (json['styleTags'] as List<dynamic>)
        .map((e) => StyleTagResponse.fromJson(e as Map<String, dynamic>))
        .toList(),
    matchCurrentSeason: json['matchCurrentSeason'] as bool,
    feedCleared: json['feedCleared'] as bool?,
    additionalProperties:
        UserProfileResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : UserProfileResponse._readExtras(
            UserProfileResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$UserProfileResponseToJson(
  UserProfileResponse instance,
) => <String, dynamic>{
  'displayName': ?instance.displayName,
  'birthDate': ?instance.birthDate,
  'sex': ?UserProfileResponse._write_sex(instance.sex),
  'heightCm': ?instance.heightCm,
  'weightKg': ?instance.weightKg,
  'footLengthCm': ?instance.footLengthCm,
  'averageBudgetPerOutfit': ?instance.averageBudgetPerOutfit,
  'currency': ?instance.currency,
  'styleTags': instance.styleTags.map((e) => e.toJson()).toList(),
  'matchCurrentSeason': instance.matchCurrentSeason,
  'feedCleared': ?instance.feedCleared,
};
