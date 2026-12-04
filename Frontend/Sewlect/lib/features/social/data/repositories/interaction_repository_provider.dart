import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/network/sewlect_api_provider.dart';
import 'package:sewlect/features/social/data/repositories/api_interaction_repository.dart';
import 'package:sewlect/features/social/domain/repositories/interaction_repository.dart';

part 'interaction_repository_provider.g.dart';

@Riverpod(keepAlive: true)
InteractionRepository interactionRepository(Ref ref) {
  final api = ref.watch(sewlectApiProvider);
  return ApiInteractionRepository(interactions: api.socialInteractions);
}
