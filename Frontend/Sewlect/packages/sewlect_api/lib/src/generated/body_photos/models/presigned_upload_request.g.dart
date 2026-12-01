// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'presigned_upload_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PresignedUploadRequest _$PresignedUploadRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['photoType'],
    disallowNullValues: const ['photoType'],
  );
  return PresignedUploadRequest(
    photoType: PresignedUploadRequest._read_photoType(json['photoType']),
    additionalProperties:
        PresignedUploadRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : PresignedUploadRequest._readExtras(
            PresignedUploadRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PresignedUploadRequestToJson(
  PresignedUploadRequest instance,
) => <String, dynamic>{
  'photoType': ?PresignedUploadRequest._write_photoType(instance.photoType),
};
