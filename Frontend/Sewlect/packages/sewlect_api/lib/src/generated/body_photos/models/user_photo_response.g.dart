// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_photo_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserPhotoResponse _$UserPhotoResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['photoType', 'downloadUrl'],
    disallowNullValues: const ['photoType', 'downloadUrl'],
  );
  return UserPhotoResponse(
    photoType: UserPhotoResponse._read_photoType(json['photoType']),
    downloadUrl: json['downloadUrl'] as String,
    additionalProperties:
        UserPhotoResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : UserPhotoResponse._readExtras(
            UserPhotoResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$UserPhotoResponseToJson(UserPhotoResponse instance) =>
    <String, dynamic>{
      'photoType': ?UserPhotoResponse._write_photoType(instance.photoType),
      'downloadUrl': instance.downloadUrl,
    };
