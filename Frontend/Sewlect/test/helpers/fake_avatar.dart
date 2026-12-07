import 'dart:typed_data';
import 'dart:ui';

import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/profile/profile.dart';

final class FakeAvatarRepository implements AvatarRepository {
  final List<Uint8List> uploads = [];
  int removals = 0;
  AppFailure? failure;

  /// What the account holds after the next successful upload.
  Avatar? lastUploaded;

  @override
  Future<Avatar> upload(Uint8List jpegBytes) async {
    if (failure case final failure?) {
      throw failure;
    }
    uploads.add(jpegBytes);
    return lastUploaded = Avatar(
      url: Uri.parse('https://r2.test/avatar'),
      updatedAt: DateTime.utc(2026, 12, 6, 10),
    );
  }

  @override
  Future<void> remove() async {
    if (failure case final failure?) {
      throw failure;
    }
    removals++;
  }
}

/// Records the crop region and returns bytes that stand for the cropped JPEG.
final class FakeAvatarCropper implements AvatarCropper {
  final List<Rect> regions = [];
  final Uint8List output = Uint8List.fromList([9, 9, 9]);

  @override
  Future<Uint8List> crop(Uint8List source, Rect region) async {
    regions.add(region);
    return output;
  }
}
