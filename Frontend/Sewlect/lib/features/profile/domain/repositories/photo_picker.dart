import 'dart:typed_data';

import 'package:sewlect/features/profile/domain/enums/photo_source.dart';

abstract interface class PhotoPicker {
  Future<Uint8List?> pick(PhotoSource source);
}
