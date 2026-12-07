import 'dart:typed_data';
import 'dart:ui';

abstract interface class AvatarCropper {
  /// Cuts [region] (in pixels of [source]) out of the photo and returns it as a
  /// square JPEG without metadata.
  Future<Uint8List> crop(Uint8List source, Rect region);
}
