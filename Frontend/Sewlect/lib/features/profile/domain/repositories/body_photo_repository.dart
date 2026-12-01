import 'dart:typed_data';

import 'package:sewlect/features/profile/domain/enums/photo_type.dart';
import 'package:sewlect/features/profile/domain/models/body_photo.dart';

abstract interface class BodyPhotoRepository {
  Future<BodyPhoto> upload(PhotoType type, Uint8List jpegBytes);

  Future<List<BodyPhoto>> list();
}
