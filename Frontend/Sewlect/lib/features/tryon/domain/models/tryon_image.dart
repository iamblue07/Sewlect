import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'tryon_image.freezed.dart';

@freezed
abstract class TryonImage with _$TryonImage {
  const factory({required Uint8List bytes, required String mimeType}) =
      _TryonImage;
}
