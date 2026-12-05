import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/failure_error_state.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/profile/data/repositories/default_model_repository_provider.dart';
import 'package:sewlect/features/profile/domain/enums/photo_type.dart';
import 'package:sewlect/features/profile/domain/models/default_model.dart';
import 'package:sewlect/features/profile/presentation/controllers/body_photos.dart';
import 'package:sewlect/features/profile/presentation/controllers/current_profile.dart';
import 'package:sewlect/features/profile/presentation/controllers/profile_image_factory.dart';
import 'package:sewlect/features/profile/presentation/state/body_photos_state.dart';
import 'package:sewlect/features/profile/presentation/widgets/body_photo_sheet.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class BodyPhotosCard extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final photos = ref.watch(bodyPhotosProvider);
    final gap = SizedBox(width: context.sewlect.spacing.s12);

    return SewlectSectionCard(
      title: l10n.profileBodyPhotos,
      subtitle: l10n.profileBodyPhotosSubtitle,
      child: switch (photos) {
        AsyncValue(:final value?) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _slot(context, ref, value, PhotoType.front)),
            gap,
            Expanded(child: _slot(context, ref, value, PhotoType.back)),
          ],
        ),
        AsyncValue(:final error?) => FailureErrorState(
          error: error,
          retrying: photos.isLoading,
          onRetry: () => ref.invalidate(bodyPhotosProvider),
          compact: true,
        ),
        _ => Row(
          children: [
            const Expanded(child: _SlotSkeleton()),
            gap,
            const Expanded(child: _SlotSkeleton()),
          ],
        ),
      },
    );
  }

  Widget _slot(
    BuildContext context,
    WidgetRef ref,
    BodyPhotosState state,
    PhotoType type,
  ) {
    final l10n = context.l10n;
    final url = state.urls[type];
    final images = ref.watch(profileImageFactoryProvider);
    final front = type == PhotoType.front;

    return SewlectPhotoSlot(
      title: front ? l10n.profileFrontSlot : l10n.profileBackSlot,
      caption: front
          ? l10n.profileFrontCaption
          : url == null
          ? l10n.profileAddBack
          : l10n.profileBackCaption,
      semanticLabel: front
          ? l10n.profileFrontPhotoLabel
          : l10n.profileBackPhotoLabel,
      image: url == null ? null : images(url),
      busy: state.replacing == type,
      busyLabel: l10n.profileUploadingPhoto,
      onImageError: url == null
          ? null
          : () => unawaited(
              ref.read(bodyPhotosProvider.notifier).photoUnavailable(url),
            ),
      onPressed: state.replacing != null
          ? null
          : () => unawaited(_replace(context, ref, type, exists: url != null)),
    );
  }

  Future<void> _replace(
    BuildContext context,
    WidgetRef ref,
    PhotoType type, {
    required bool exists,
  }) async {
    final sex = ref.read(currentProfileProvider).value?.sex;
    final photos = ref.read(bodyPhotosProvider.notifier);
    final choice = await showBodyPhotoSheet(
      context,
      type: type,
      warn: type == PhotoType.front && exists,
      models: type == PhotoType.front && sex != null
          ? ref.read(defaultModelRepositoryProvider).modelsFor(sex)
          : const <DefaultModel>[],
    );
    switch (choice) {
      case BodyPhotoFromModel(:final model):
        await photos.replaceWithModel(model);
      case BodyPhotoFromSource(:final source):
        await photos.replaceFrom(type, source);
      case null:
        return;
    }
  }
}

class _SlotSkeleton extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    return AspectRatio(
      aspectRatio: theme.profile.photoAspectRatio,
      child: SewlectSkeleton.box(
        height: double.infinity,
        radius: theme.radii.tile,
      ),
    );
  }
}
