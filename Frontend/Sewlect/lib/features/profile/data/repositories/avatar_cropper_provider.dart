import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/features/profile/data/repositories/photo_preparer.dart';
import 'package:sewlect/features/profile/domain/repositories/avatar_cropper.dart';

part 'avatar_cropper_provider.g.dart';

@Riverpod(keepAlive: true)
AvatarCropper avatarCropper(Ref ref) => const PhotoPreparer();
