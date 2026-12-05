import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sewlect/features/profile/data/repositories/photo_preparer.dart';
import 'package:sewlect/features/profile/domain/enums/photo_source.dart';
import 'package:sewlect/features/profile/domain/models/unreadable_photo_exception.dart';
import 'package:sewlect/features/profile/domain/repositories/photo_picker.dart';

final class ImagePickerPhotoPicker implements PhotoPicker {
  new({required this._picker, required this._preparer});

  final ImagePicker _picker;
  final PhotoPreparer _preparer;

  @override
  Future<Uint8List?> pick(PhotoSource source) async {
    final XFile? file;
    try {
      file = await _picker.pickImage(
        source: switch (source) {
          PhotoSource.camera => ImageSource.camera,
          PhotoSource.gallery => ImageSource.gallery,
        },
        requestFullMetadata: false,
      );
    } on PlatformException catch (error) {
      throw UnreadablePhotoException(error);
    }
    if (file == null) {
      return null;
    }
    return await _preparer.prepare(await file.readAsBytes());
  }
}
