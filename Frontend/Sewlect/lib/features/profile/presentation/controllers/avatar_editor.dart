import 'dart:async';
import 'dart:typed_data';
import 'dart:ui';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/feedback/toast_tone.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/features/profile/data/repositories/avatar_cropper_provider.dart';
import 'package:sewlect/features/profile/data/repositories/avatar_repository_provider.dart';
import 'package:sewlect/features/profile/data/repositories/photo_picker_provider.dart';
import 'package:sewlect/features/profile/domain/enums/photo_source.dart';
import 'package:sewlect/features/profile/domain/models/unreadable_photo_exception.dart';
import 'package:sewlect/features/profile/presentation/controllers/current_account.dart';

part 'avatar_editor.g.dart';

/// Changes the profile picture. The state is true while a picture is being
/// uploaded or removed.
@Riverpod(keepAlive: true, retry: noAutomaticRetry)
class AvatarEditor extends _$AvatarEditor {
  int _generation = 0;
  DateTime? _refetchedFor;

  @override
  bool build() {
    _generation++;
    _refetchedFor = null;
    ref.watch(sessionControllerProvider);
    return false;
  }

  /// Opens the camera or gallery. Returns the photo, or null when the person
  /// backed out or the photo could not be used.
  Future<Uint8List?> pick(PhotoSource source) async {
    if (state) {
      return null;
    }
    try {
      return await ref.read(photoPickerProvider).pick(source);
    } on UnreadablePhotoException {
      ref
          .read(toastControllerProvider.notifier)
          .show(
            (l10n) => l10n.onboardingPhotoUnreadable,
            tone: ToastTone.error,
          );
      return null;
    }
  }

  /// Crops [source] to [region], uploads it and refreshes the account.
  /// Returns whether the new picture was saved.
  Future<bool> upload(Uint8List source, Rect region) async {
    if (state) {
      return false;
    }
    state = true;
    final generation = _generation;
    final toasts = ref.read(toastControllerProvider.notifier);
    try {
      final jpeg = await ref.read(avatarCropperProvider).crop(source, region);
      await ref.read(avatarRepositoryProvider).upload(jpeg);
      if (generation != _generation) {
        return false;
      }
      await ref.read(currentAccountProvider.notifier).refresh();
      toasts.show((l10n) => l10n.avatarUpdated);
      return true;
    } on UnreadablePhotoException {
      toasts.show(
        (l10n) => l10n.onboardingPhotoUnreadable,
        tone: ToastTone.error,
      );
      return false;
    } on AppFailure catch (failure) {
      if (generation == _generation) {
        toasts.showFailure(failure);
      }
      return false;
    } finally {
      _finish(generation);
    }
  }

  Future<void> remove() async {
    if (state) {
      return;
    }
    state = true;
    final generation = _generation;
    final toasts = ref.read(toastControllerProvider.notifier);
    try {
      await ref.read(avatarRepositoryProvider).remove();
      if (generation != _generation) {
        return;
      }
      await ref.read(currentAccountProvider.notifier).refresh();
      toasts.show((l10n) => l10n.avatarRemoved);
    } on AppFailure catch (failure) {
      if (generation == _generation) {
        toasts.showFailure(failure);
      }
    } finally {
      _finish(generation);
    }
  }

  /// The picture failed to load, which usually means its link has expired.
  /// Reads the account once more for a fresh link, once per picture.
  Future<void> imageUnavailable(DateTime updatedAt) async {
    if (_refetchedFor == updatedAt) {
      return;
    }
    _refetchedFor = updatedAt;
    await ref.read(currentAccountProvider.notifier).refresh();
  }

  void _finish(int generation) {
    if (ref.mounted && generation == _generation) {
      state = false;
    }
  }
}
