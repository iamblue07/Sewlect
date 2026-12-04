import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/network/sewlect_api_provider.dart';
import 'package:sewlect/features/outfit/data/repositories/api_outfit_repository.dart';
import 'package:sewlect/features/outfit/domain/repositories/outfit_repository.dart';

part 'outfit_repository_provider.g.dart';

@Riverpod(keepAlive: true)
OutfitRepository outfitRepository(Ref ref) {
  final api = ref.watch(sewlectApiProvider);
  return ApiOutfitRepository(
    outfits: api.outfits,
    editing: api.outfitEditing,
    products: api.products,
    prompts: api.aiPrompt,
  );
}
