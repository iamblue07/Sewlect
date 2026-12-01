// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'confirm_photo_upload_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConfirmPhotoUploadRequest _$ConfirmPhotoUploadRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['photoType'],
    disallowNullValues: const ['photoType'],
  );
  return ConfirmPhotoUploadRequest(
    photoType: ConfirmPhotoUploadRequest._read_photoType(json['photoType']),
    additionalProperties:
        ConfirmPhotoUploadRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : ConfirmPhotoUploadRequest._readExtras(
            ConfirmPhotoUploadRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ConfirmPhotoUploadRequestToJson(
  ConfirmPhotoUploadRequest instance,
) => <String, dynamic>{
  'photoType': ?ConfirmPhotoUploadRequest._write_photoType(instance.photoType),
};
