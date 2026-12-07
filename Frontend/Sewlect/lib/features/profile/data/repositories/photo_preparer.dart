import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:sewlect/features/profile/domain/models/unreadable_photo_exception.dart';
import 'package:sewlect/features/profile/domain/repositories/avatar_cropper.dart';

final class PhotoPreparer implements AvatarCropper {
  const new();

  static const maxEdge = 2048;
  static const normalizingQuality = 95;
  static const uploadQuality = 85;
  static const avatarEdge = 512;

  @override
  Future<Uint8List> crop(Uint8List source, ui.Rect region) async {
    try {
      final codec = await ui.instantiateImageCodec(source);
      final frame = await codec.getNextFrame();
      codec.dispose();
      final image = frame.image;
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      final edge = avatarEdge.toDouble();
      canvas.drawImageRect(
        image,
        region,
        ui.Rect.fromLTWH(0, 0, edge, edge),
        ui.Paint()..filterQuality = ui.FilterQuality.high,
      );
      image.dispose();
      final picture = recorder.endRecording();
      final square = await picture.toImage(avatarEdge, avatarEdge);
      picture.dispose();
      final png = await square.toByteData(format: ui.ImageByteFormat.png);
      square.dispose();
      if (png == null) {
        throw const FormatException('Could not encode the cropped photo.');
      }
      return await _compress(
        png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes),
        width: avatarEdge,
        height: avatarEdge,
        quality: uploadQuality,
        correctOrientation: false,
      );
    } on Exception catch (error) {
      throw UnreadablePhotoException(error);
    }
  }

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
