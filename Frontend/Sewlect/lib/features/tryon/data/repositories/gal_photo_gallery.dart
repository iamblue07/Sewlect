import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/tryon/domain/repositories/photo_gallery.dart';

final class GalPhotoGallery implements PhotoGallery {
  static const album = 'Sewlect';

  @override
  Future<void> save(Uint8List bytes, {required String name}) async {
    try {
      if (!await Gal.hasPermission(toAlbum: true) &&
          !await Gal.requestPermission(toAlbum: true)) {
        throw const AppFailure.forbidden();
      }
      await Gal.putImageBytes(bytes, album: album, name: name);
    } on GalException catch (error) {
      throw AppFailure.unexpected(message: error.type.message);
    } on PlatformException catch (error) {
      throw AppFailure.unexpected(message: error.message);
    } on MissingPluginException catch (error) {
      throw AppFailure.unexpected(message: error.message);
    }
  }
}
