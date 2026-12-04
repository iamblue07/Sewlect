import 'package:flutter/painting.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'tryon_image_factory.g.dart';

typedef TryonImageFactory = ImageProvider Function(Uri url);

@Riverpod(keepAlive: true)
TryonImageFactory tryonImageFactory(Ref ref) =>
    (url) => NetworkImage(url.toString());
