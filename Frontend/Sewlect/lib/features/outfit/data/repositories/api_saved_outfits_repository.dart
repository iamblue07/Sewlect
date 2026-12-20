import 'package:sewlect/core/network/guard_api_call.dart';
import 'package:sewlect/core/paging/paged.dart';
import 'package:sewlect/features/outfit/data/mappers/outfit_list_mapper.dart';
import 'package:sewlect/features/outfit/domain/models/outfit.dart';
import 'package:sewlect/features/outfit/domain/repositories/saved_outfits_repository.dart';
import 'package:sewlect_api/sewlect_api.dart';

final class ApiSavedOutfitsRepository implements SavedOutfitsRepository {
  new({required this._interactions});

  final SocialInteractionsClient _interactions;

  @override
  Future<Paged<Outfit>> saved({
    required int pageIndex,
    required int size,
  }) async => (await guardApiCall(
    () => _interactions.listSaved(page: pageIndex, size: size),
  )).toDomain();

  @override
  Future<Paged<Outfit>> liked({
    required int pageIndex,
    required int size,
  }) async => (await guardApiCall(
    () => _interactions.listLiked(page: pageIndex, size: size),
  )).toDomain();
}
