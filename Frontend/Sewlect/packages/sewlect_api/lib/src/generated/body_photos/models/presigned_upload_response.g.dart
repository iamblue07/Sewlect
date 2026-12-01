// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'presigned_upload_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PresignedUploadResponse _$PresignedUploadResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['uploadUrl', 'expiresAt'],
    disallowNullValues: const ['uploadUrl', 'expiresAt'],
  );
  return PresignedUploadResponse(
    uploadUrl: json['uploadUrl'] as String,
    expiresAt: PresignedUploadResponse._read_expiresAt(json['expiresAt']),
    additionalProperties:
        PresignedUploadResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : PresignedUploadResponse._readExtras(
            PresignedUploadResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PresignedUploadResponseToJson(
  PresignedUploadResponse instance,
) => <String, dynamic>{
  'uploadUrl': instance.uploadUrl,
  'expiresAt': ?PresignedUploadResponse._write_expiresAt(instance.expiresAt),
};
