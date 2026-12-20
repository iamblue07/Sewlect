import 'package:sewlect/core/paging/paged.dart';
import 'package:sewlect/features/outfit/data/mappers/outfit_mapper.dart';
import 'package:sewlect/features/outfit/domain/models/outfit.dart';
import 'package:sewlect_api/sewlect_api.dart' as api;

extension SavedOutfitsResponseMapper on api.SavedOutfitsResponse {
  Paged<Outfit> toDomain() => Paged.of(
    items: [for (final outfit in items) outfit.toDomain()],
    page: page,
    totalPages: totalPages,
    totalElements: totalElements,
  );
}
