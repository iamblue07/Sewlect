import 'dart:typed_data';

import 'package:sewlect/features/profile/profile.dart';

final class FakePhotoPicker implements PhotoPicker {
  Future<Uint8List?> Function(PhotoSource source)? answer;
  final List<PhotoSource> picks = [];

  @override
  Future<Uint8List?> pick(PhotoSource source) {
    picks.add(source);
    return answer?.call(source) ??
        Future.value(Uint8List.fromList([0xFF, 0xD8, 0xFF]));
  }
}
