import 'dart:async';
import 'dart:typed_data';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/feedback/toast_tone.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/core/session/session_state.dart';
import 'package:sewlect/features/profile/data/repositories/body_photo_repository_provider.dart';
import 'package:sewlect/features/profile/data/repositories/default_model_repository_provider.dart';
import 'package:sewlect/features/profile/data/repositories/photo_picker_provider.dart';
import 'package:sewlect/features/profile/domain/enums/photo_source.dart';
import 'package:sewlect/features/profile/domain/enums/photo_type.dart';
import 'package:sewlect/features/profile/domain/models/default_model.dart';
import 'package:sewlect/features/profile/domain/models/unreadable_photo_exception.dart';
import 'package:sewlect/features/profile/presentation/controllers/current_account.dart';
import 'package:sewlect/features/profile/presentation/state/body_photos_state.dart';

part 'body_photos.g.dart';

@Riverpod(keepAlive: true, retry: noAutomaticRetry)
class BodyPhotos extends _$BodyPhotos {
  int _generation = 0;
  bool _refetched = false;

  @override
  FutureOr<BodyPhotosState> build() {
    _generation++;
    _refetched = false;
    return switch (ref.watch(sessionControllerProvider)) {
      SessionSignedIn() => _load(),
      SessionUnknown() || SessionSignedOut() => const BodyPhotosState(),
    };
  }

  Future<BodyPhotosState> _load() async => BodyPhotosState(urls: await _list());

  Future<void> refresh() async {
    if (state.value?.replacing != null) {
      return;
    }
    ref.invalidateSelf();
    await future.then<void>((_) {}, onError: (Object _) {});
  }

  Future<void> replaceFrom(PhotoType type, PhotoSource source) =>
      _replace(type, () => ref.read(photoPickerProvider).pick(source));

  Future<void> replaceWithModel(DefaultModel model) => _replace(
    PhotoType.front,
    () => ref.read(defaultModelRepositoryProvider).load(model),
  );

  Future<void> photoUnavailable(Uri url) async {
    final current = state.value;
    if (_refetched || current == null || !current.urls.containsValue(url)) {
      return;
    }
    _refetched = true;
    final generation = _generation;
    try {
      final urls = await _list();
      _update(generation, (latest) => latest.copyWith(urls: urls));
    } on AppFailure {
      return;
    }
  }

  Future<Map<PhotoType, Uri>> _list() async {
    final photos = await ref.read(bodyPhotoRepositoryProvider).list();
    return {for (final photo in photos) photo.type: photo.downloadUrl};
  }

  Future<void> _replace(
    PhotoType type,
    Future<Uint8List?> Function() read,
  ) async {
    final current = state.value;
    if (current == null || current.replacing != null) {
      return;
    }
    state = AsyncData(current.copyWith(replacing: type));
    final generation = _generation;
    final toasts = ref.read(toastControllerProvider.notifier);
    final repository = ref.read(bodyPhotoRepositoryProvider);
    final account = ref.read(currentAccountProvider.notifier);
    try {
      final bytes = await read();
      if (bytes == null || generation != _generation) {
        _update(generation, (latest) => latest.copyWith(replacing: null));
        return;
      }
      final photo = await repository.upload(type, bytes);
      if (generation != _generation) {
        return;
      }
      _refetched = false;
      _update(
        generation,
        (latest) => latest.copyWith(
          urls: {...latest.urls, type: photo.downloadUrl},
          replacing: null,
        ),
      );
      toasts.show((l10n) => l10n.profilePhotoUpdated);
      unawaited(account.refresh());
    } on UnreadablePhotoException {
      _update(generation, (latest) => latest.copyWith(replacing: null));
      toasts.show(
        (l10n) => l10n.onboardingPhotoUnreadable,
        tone: ToastTone.error,
      );
    } on AppFailure catch (failure) {
      if (generation != _generation) {
        return;
      }
      _update(generation, (latest) => latest.copyWith(replacing: null));
      toasts.showFailure(failure);
    }
  }

  void _update(
    int generation,
    BodyPhotosState Function(BodyPhotosState latest) change,
  ) {
    if (!ref.mounted || generation != _generation) {
      return;
    }
    if (state.value case final latest?) {
      state = AsyncData(change(latest));
    }
  }
}
