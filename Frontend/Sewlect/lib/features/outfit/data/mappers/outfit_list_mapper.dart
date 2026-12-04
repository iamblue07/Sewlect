import 'package:sewlect/features/outfit/data/mappers/outfit_mapper.dart';
import 'package:sewlect/features/outfit/domain/models/outfit_list_page.dart';
import 'package:sewlect_api/sewlect_api.dart' as api;

extension SavedOutfitsResponseMapper on api.SavedOutfitsResponse {
  OutfitListPage toDomain() => OutfitListPage(
    outfits: [for (final outfit in items) outfit.toDomain()],
    pageIndex: page,
    totalCount: totalElements,
    hasMore: page + 1 < totalPages,
  );
}
