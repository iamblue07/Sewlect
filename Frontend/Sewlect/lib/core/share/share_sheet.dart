import 'dart:typed_data';

abstract interface class ShareSheet {
  Future<void> share({required String text, String? subject});

  Future<void> shareFile({
    required Uint8List bytes,
    required String name,
    required String mimeType,
    String? text,
    String? subject,
  });
}
