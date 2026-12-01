import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/network/sewlect_api_provider.dart';
import 'package:sewlect/features/profile/data/repositories/api_profile_repository.dart';
import 'package:sewlect/features/profile/domain/repositories/profile_repository.dart';

part 'profile_repository_provider.g.dart';

@Riverpod(keepAlive: true)
ProfileRepository profileRepository(Ref ref) {
  final api = ref.watch(sewlectApiProvider);
  return ApiProfileRepository(profile: api.profile, styleTags: api.styleTags);
}
