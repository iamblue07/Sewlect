import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/network/sewlect_api_provider.dart';
import 'package:sewlect/core/network/storage_uploader_provider.dart';
import 'package:sewlect/features/profile/data/repositories/api_avatar_repository.dart';
import 'package:sewlect/features/profile/domain/repositories/avatar_repository.dart';

part 'avatar_repository_provider.g.dart';

@Riverpod(keepAlive: true)
AvatarRepository avatarRepository(Ref ref) => ApiAvatarRepository(
  client: ref.watch(sewlectApiProvider).profilePicture,
  storage: ref.watch(storageUploaderProvider),
);
