import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

@immutable
final class FailingImage extends ImageProvider<FailingImage> {
  const new();

  @override
  Future<FailingImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    FailingImage key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(
    Future<ImageInfo>.error(StateError('The image could not be loaded.')),
  );

  @override
  bool operator ==(Object other) => other is FailingImage;

  @override
  int get hashCode => (FailingImage).hashCode;
}
