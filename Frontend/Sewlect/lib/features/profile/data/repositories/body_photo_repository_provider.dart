import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/network/sewlect_api_provider.dart';
import 'package:sewlect/core/network/storage_uploader_provider.dart';
import 'package:sewlect/features/profile/data/repositories/api_body_photo_repository.dart';
import 'package:sewlect/features/profile/domain/repositories/body_photo_repository.dart';

part 'body_photo_repository_provider.g.dart';

@Riverpod(keepAlive: true)
BodyPhotoRepository bodyPhotoRepository(Ref ref) => ApiBodyPhotoRepository(
  client: ref.watch(sewlectApiProvider).bodyPhotos,
  storage: ref.watch(storageUploaderProvider),
);
