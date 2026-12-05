import 'package:image_picker/image_picker.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/features/profile/data/repositories/image_picker_photo_picker.dart';
import 'package:sewlect/features/profile/data/repositories/photo_preparer.dart';
import 'package:sewlect/features/profile/domain/repositories/photo_picker.dart';

part 'photo_picker_provider.g.dart';

@Riverpod(keepAlive: true)
PhotoPicker photoPicker(Ref ref) => ImagePickerPhotoPicker(
  picker: ImagePicker(),
  preparer: const PhotoPreparer(),
);
