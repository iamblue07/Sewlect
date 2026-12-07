import 'dart:typed_data';

import 'package:sewlect/features/profile/domain/models/avatar.dart';

abstract interface class AvatarRepository {
  Future<Avatar> upload(Uint8List jpegBytes);

  Future<void> remove();
}
