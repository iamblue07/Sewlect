import 'dart:typed_data';

abstract interface class PhotoGallery {
  Future<void> save(Uint8List bytes, {required String name});
}
