// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_wear_profile_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminWearProfileResponse _$AdminWearProfileResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['productId', 'facts'],
    disallowNullValues: const ['productId', 'facts'],
  );
  return AdminWearProfileResponse(
    productId: json['productId'] as String,
    name: json['name'] as String?,
    articleType: json['articleType'] as String?,
    garmentRole: AdminWearProfileResponse._read_garmentRole(
      json['garmentRole'],
    ),
    profiledAt: AdminWearProfileResponse._read_profiledAt(json['profiledAt']),
    facts: (json['facts'] as List<dynamic>)
        .map((e) => WearFactResponse.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        AdminWearProfileResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : AdminWearProfileResponse._readExtras(
            AdminWearProfileResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AdminWearProfileResponseToJson(
  AdminWearProfileResponse instance,
) => <String, dynamic>{
  'productId': instance.productId,
  'name': ?instance.name,
  'articleType': ?instance.articleType,
  'garmentRole': ?AdminWearProfileResponse._write_garmentRole(
    instance.garmentRole,
  ),
  'profiledAt': ?AdminWearProfileResponse._write_profiledAt(
    instance.profiledAt,
  ),
  'facts': instance.facts.map((e) => e.toJson()).toList(),
};
