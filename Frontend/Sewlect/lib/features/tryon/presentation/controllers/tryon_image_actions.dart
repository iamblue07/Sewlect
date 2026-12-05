import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/feedback/toast_tone.dart';
import 'package:sewlect/core/share/share_sheet.dart';
import 'package:sewlect/core/share/share_sheet_provider.dart';
import 'package:sewlect/features/tryon/data/repositories/photo_gallery_provider.dart';
import 'package:sewlect/features/tryon/data/repositories/tryon_image_repository_provider.dart';
import 'package:sewlect/features/tryon/domain/models/tryon_image.dart';
import 'package:sewlect/features/tryon/domain/repositories/photo_gallery.dart';
import 'package:sewlect/features/tryon/domain/repositories/tryon_image_repository.dart';

part 'tryon_image_actions.g.dart';

class TryonImageSource {
  const new({
    required this.requestId,
    required this.url,
    required this.refresh,
    required this.onExpired,
    required this.isActive,
  });

  final String requestId;
  final Uri? url;
  final Future<Uri?> Function() refresh;
  final void Function() onExpired;
  final bool Function() isActive;
}

final class TryonImageActions {
  new({
    required this._images,
    required this._gallery,
    required this._shareSheet,
    required this._toasts,
  });

  final TryonImageRepository _images;
  final PhotoGallery _gallery;
  final ShareSheet _shareSheet;
  final ToastController _toasts;

  Future<void> save(TryonImageSource source) async {
    final image = await _download(source);
    if (image == null) {
      return;
    }
    try {
      await _gallery.save(
        image.bytes,
        name: 'sewlect-tryon-${source.requestId}',
      );
      _toasts.show((l10n) => l10n.tryonSaved);
    } on AppFailure {
      _toasts.show((l10n) => l10n.tryonSaveFailed, tone: ToastTone.error);
    }
  }

  Future<void> share(
    TryonImageSource source, {
    String? text,
    String? subject,
  }) async {
    final image = await _download(source);
    if (image == null) {
      return;
    }
    try {
      await _shareSheet.shareFile(
        bytes: image.bytes,
        name: 'sewlect-tryon.${_extensionFor(image.mimeType)}',
        mimeType: image.mimeType,
        text: text,
        subject: subject,
      );
    } on AppFailure catch (error) {
      _toasts.showFailure(error);
    }
  }

  Future<TryonImage?> _download(TryonImageSource source) async {
    var refetched = false;
    var url = source.url;
    while (url != null) {
      try {
        return await _images.download(url);
      } on ForbiddenFailure catch (error) {
        if (!source.isActive()) {
          return null;
        }
        if (refetched) {
          source.onExpired();
          _toasts.showFailure(error);
          return null;
        }
        refetched = true;
        try {
          url = await source.refresh();
        } on AppFailure catch (error) {
          _toasts.showFailure(error);
          return null;
        }
      } on AppFailure catch (error) {
        _toasts.showFailure(error);
        return null;
      }
    }
    return null;
  }

  static String _extensionFor(String mimeType) => switch (mimeType) {
    'image/png' => 'png',
    'image/webp' => 'webp',
    _ => 'jpg',
  };
}

@Riverpod(keepAlive: true)
TryonImageActions tryonImageActions(Ref ref) => TryonImageActions(
  images: ref.watch(tryonImageRepositoryProvider),
  gallery: ref.watch(photoGalleryProvider),
  shareSheet: ref.watch(shareSheetProvider),
  toasts: ref.watch(toastControllerProvider.notifier),
);
