import 'package:flutter/painting.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'profile_image_factory.g.dart';

typedef ProfileImageFactory = ImageProvider Function(Uri url);

@Riverpod(keepAlive: true)
ProfileImageFactory profileImageFactory(Ref ref) =>
    (url) => NetworkImage(url.toString());
