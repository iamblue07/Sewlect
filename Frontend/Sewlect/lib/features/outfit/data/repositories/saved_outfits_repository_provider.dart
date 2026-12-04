import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/network/sewlect_api_provider.dart';
import 'package:sewlect/features/outfit/data/repositories/api_saved_outfits_repository.dart';
import 'package:sewlect/features/outfit/domain/repositories/saved_outfits_repository.dart';

part 'saved_outfits_repository_provider.g.dart';

@Riverpod(keepAlive: true)
SavedOutfitsRepository savedOutfitsRepository(Ref ref) =>
    ApiSavedOutfitsRepository(
      interactions: ref.watch(sewlectApiProvider).socialInteractions,
    );
