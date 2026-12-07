// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'avatar_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AvatarResponse _$AvatarResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['url', 'updatedAt'],
    disallowNullValues: const ['url', 'updatedAt'],
  );
  return AvatarResponse(
    url: json['url'] as String,
    updatedAt: AvatarResponse._read_updatedAt(json['updatedAt']),
    additionalProperties:
        AvatarResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : AvatarResponse._readExtras(
            AvatarResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AvatarResponseToJson(AvatarResponse instance) =>
    <String, dynamic>{
      'url': instance.url,
      'updatedAt': ?AvatarResponse._write_updatedAt(instance.updatedAt),
    };
