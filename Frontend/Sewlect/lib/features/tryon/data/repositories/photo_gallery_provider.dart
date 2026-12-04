import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/features/tryon/data/repositories/gal_photo_gallery.dart';
import 'package:sewlect/features/tryon/domain/repositories/photo_gallery.dart';

part 'photo_gallery_provider.g.dart';

@Riverpod(keepAlive: true)
PhotoGallery photoGallery(Ref ref) => GalPhotoGallery();
