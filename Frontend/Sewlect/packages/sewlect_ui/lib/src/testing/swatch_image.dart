import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

@immutable
final class SwatchImage extends ImageProvider<SwatchImage> {
  const new({required this.color, this.width = 200, this.height = 300});

  final Color color;
  final int width;
  final int height;

  @override
  Future<SwatchImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    SwatchImage key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(_render());

  Future<ImageInfo> _render() async {
    final bounds = Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble());
    final recorder = ui.PictureRecorder();
    Canvas(recorder)
      ..drawRect(
        bounds,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color.lerp(color, const Color(0xFFFFFFFF), 0.35)!, color],
          ).createShader(bounds),
      )
      ..drawCircle(
        Offset(bounds.width / 2, bounds.height * 0.22),
        bounds.width * 0.14,
        Paint()..color = const Color(0x66FFFFFF),
      );
    final image = await recorder.endRecording().toImage(width, height);
    return ImageInfo(image: image);
  }

  @override
  bool operator ==(Object other) =>
      other is SwatchImage &&
      other.color == color &&
      other.width == width &&
      other.height == height;

  @override
  int get hashCode => Object.hash(color, width, height);
}
