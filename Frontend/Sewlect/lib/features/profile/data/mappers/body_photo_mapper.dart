import 'package:sewlect/features/profile/domain/enums/photo_type.dart';
import 'package:sewlect/features/profile/domain/models/body_photo.dart';
import 'package:sewlect_api/sewlect_api.dart' as api;

extension BodyPhotoMapper on api.UserPhotoResponse {
  BodyPhoto? toDomain() => switch (photoType) {
    api.UserPhotoResponsePhotoTypeKnown(:final value) => BodyPhoto(
      type: switch (value) {
        api.UserPhotoResponsePhotoTypeValue.front => PhotoType.front,
        api.UserPhotoResponsePhotoTypeValue.back => PhotoType.back,
      },
      downloadUrl: Uri.parse(downloadUrl),
    ),
    api.UserPhotoResponsePhotoTypeUnknown() => null,
  };
}

extension PhotoTypeMapper on PhotoType {
  api.PresignedUploadRequestPhotoType toUploadRequest() => switch (this) {
    PhotoType.front => api.PresignedUploadRequestPhotoType.front,
    PhotoType.back => api.PresignedUploadRequestPhotoType.back,
  };

  api.ConfirmPhotoUploadRequestPhotoType toConfirmRequest() => switch (this) {
    PhotoType.front => api.ConfirmPhotoUploadRequestPhotoType.front,
    PhotoType.back => api.ConfirmPhotoUploadRequestPhotoType.back,
  };
}
