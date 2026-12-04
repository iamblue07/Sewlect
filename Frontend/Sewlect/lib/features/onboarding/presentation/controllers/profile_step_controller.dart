import 'dart:typed_data';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/feedback/toast_tone.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';
import 'package:sewlect/features/onboarding/data/repositories/default_model_repository_provider.dart';
import 'package:sewlect/features/onboarding/domain/models/default_model.dart';
import 'package:sewlect/features/onboarding/presentation/controllers/onboarding_controller.dart';
import 'package:sewlect/features/onboarding/presentation/state/photo_candidate.dart';
import 'package:sewlect/features/onboarding/presentation/state/profile_details_state.dart';
import 'package:sewlect/features/onboarding/presentation/state/profile_step_state.dart';
import 'package:sewlect/features/profile/profile.dart';

part 'profile_step_controller.g.dart';

@Riverpod(retry: noAutomaticRetry)
class ProfileStepController extends _$ProfileStepController {
  @override
  Future<ProfileStepState> build() async {
    final profile = await ref.watch(profileRepositoryProvider).getProfile();
    final account = ref.read(currentAccountProvider).value;
    return ProfileStepState(
      details: ProfileDetailsState.fromProfile(profile),
      savedSex: profile.sex,
      models: switch (profile.sex) {
        final sex? => ref.read(defaultModelRepositoryProvider).modelsFor(sex),
        null => const [],
      },
      photoUploaded: account?.onboarding.frontPhotoUploaded ?? false,
    );
  }

  ProfileStepState? get _current => state.value;

  void _update(ProfileStepState Function(ProfileStepState) change) {
    if (_current case final current?) {
      state = AsyncData(change(current));
    }
  }

  void _changeDetails(
    ProfileDetailsState Function(ProfileDetailsState) apply,
  ) => _update(
    (current) => current.copyWith(
      details: apply(current.details).copyWith(failure: null),
    ),
  );

  void changeName(String value) =>
      _changeDetails((details) => details.copyWith(name: value));

  void changeBirthDate(String value) =>
      _changeDetails((details) => details.copyWith(birthDate: value));

  void changeHeight(String value) =>
      _changeDetails((details) => details.copyWith(height: value));

  void changeWeight(String value) =>
      _changeDetails((details) => details.copyWith(weight: value));

  void changeFootLength(String value) =>
      _changeDetails((details) => details.copyWith(footLength: value));

  void chooseSex(Sex sex) => _update((current) {
    if (current.sexLocked || current.choice == sex) {
      return current;
    }
    final models = ref.read(defaultModelRepositoryProvider).modelsFor(sex);
    final keepsCandidate = switch (current.candidate) {
      ModelPhotoCandidate(:final model) => models.contains(model),
      _ => true,
    };
    return current.copyWith(
      choice: sex,
      models: models,
      candidate: keepsCandidate ? current.candidate : null,
    );
  });

  void selectModel(DefaultModel model) => _update(
    (current) => current.models.contains(model)
        ? current.copyWith(candidate: PhotoCandidate.model(model))
        : current,
  );

  void selectOwnPhoto() => _update(
    (current) => switch (current.ownPhoto) {
      final bytes? => current.copyWith(candidate: PhotoCandidate.own(bytes)),
      null => current,
    },
  );

  Future<void> pickOwnPhoto(PhotoSource source) async {
    final current = _current;
    if (current == null || current.preparingPhoto || current.saving) {
      return;
    }
    _update((current) => current.copyWith(preparingPhoto: true));
    try {
      final bytes = await ref.read(photoPickerProvider).pick(source);
      if (!ref.mounted) {
        return;
      }
      _update(
        (current) => bytes == null
            ? current.copyWith(preparingPhoto: false)
            : current.copyWith(
                preparingPhoto: false,
                ownPhoto: bytes,
                candidate: PhotoCandidate.own(bytes),
              ),
      );
    } on UnreadablePhotoException {
      if (!ref.mounted) {
        return;
      }
      _update((current) => current.copyWith(preparingPhoto: false));
      ref
          .read(toastControllerProvider.notifier)
          .show(
            (l10n) => l10n.onboardingPhotoUnreadable,
            tone: ToastTone.error,
          );
    }
  }

  Future<bool> submit() async {
    final current = _current;
    if (current == null || current.saving || current.preparingPhoto) {
      return false;
    }
    _update(
      (current) => current.copyWith(
        details: current.details.copyWith(submitted: true, failure: null),
      ),
    );
    if (!current.isComplete) {
      return false;
    }
    _update((current) => current.copyWith(saving: true));
    try {
      final profile = await ref
          .read(profileRepositoryProvider)
          .updateProfile(
            current.details.toChanges(
              sex: current.sexLocked ? null : current.choice,
            ),
          );
      if (!ref.mounted) {
        return false;
      }
      ref.invalidate(currentProfileProvider);
      _update(
        (current) =>
            current.copyWith(savedSex: profile.sex ?? current.selectedSex),
      );
      if (current.candidate case final candidate?) {
        await ref
            .read(bodyPhotoRepositoryProvider)
            .upload(PhotoType.front, await _bytesOf(candidate));
        if (!ref.mounted) {
          return false;
        }
        _update((current) => current.copyWith(photoUploaded: true));
      }
      await ref.read(onboardingControllerProvider.notifier).stepCompleted();
      if (ref.mounted) {
        _update((current) => current.copyWith(saving: false));
      }
      return true;
    } on AppFailure catch (failure) {
      if (!ref.mounted) {
        return false;
      }
      final inline = failure is ValidationFailure;
      _update(
        (current) => current.copyWith(
          saving: false,
          details: current.details.copyWith(failure: inline ? failure : null),
        ),
      );
      if (!inline) {
        ref.read(toastControllerProvider.notifier).showFailure(failure);
      }
      return false;
    }
  }

  Future<Uint8List> _bytesOf(PhotoCandidate candidate) async =>
      switch (candidate) {
        OwnPhotoCandidate(:final bytes) => bytes,
        ModelPhotoCandidate(:final model) =>
          await ref.read(defaultModelRepositoryProvider).load(model),
      };
}
