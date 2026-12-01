import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:sewlect/features/profile/domain/models/unreadable_photo_exception.dart';

final class PhotoPreparer {
  const new();

  static const maxEdge = 2048;
  static const normalizingQuality = 95;
  static const uploadQuality = 85;

  Future<Uint8List> prepare(Uint8List source) async {
    try {
      final upright = await _compress(
        source,
        width: maxEdge,
        height: maxEdge,
        quality: normalizingQuality,
        correctOrientation: true,
      );
      final (width, height) = await _dimensionsOf(upright);
      final longest = math.max(width, height);
      final scale = longest > maxEdge ? maxEdge / longest : 1.0;
      return await _compress(
        upright,
        width: math.max(1, (width * scale).round()),
        height: math.max(1, (height * scale).round()),
        quality: uploadQuality,
        correctOrientation: false,
      );
    } on Exception catch (error) {
      throw UnreadablePhotoException(error);
    }
  }

  Future<Uint8List> _compress(
    Uint8List bytes, {
    required int width,
    required int height,
    required int quality,
    required bool correctOrientation,
  }) => FlutterImageCompress.compressWithList(
    bytes,
    minWidth: width,
    minHeight: height,
    quality: quality,
    autoCorrectionAngle: correctOrientation,
  );

  Future<(int, int)> _dimensionsOf(Uint8List jpeg) async {
    final buffer = await ui.ImmutableBuffer.fromUint8List(jpeg);
    try {
      final descriptor = await ui.ImageDescriptor.encoded(buffer);
      final dimensions = (descriptor.width, descriptor.height);
      descriptor.dispose();
      return dimensions;
    } finally {
      buffer.dispose();
    }
  }
}
