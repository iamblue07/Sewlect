import 'package:sewlect/features/outfit/data/mappers/garment_role_wire.dart';
import 'package:sewlect/features/outfit/data/mappers/outfit_mapper.dart';
import 'package:sewlect/features/outfit/domain/models/alternative.dart';
import 'package:sewlect/features/outfit/domain/models/outfit_rails.dart';
import 'package:sewlect/features/outfit/domain/models/rail.dart';
import 'package:sewlect_api/sewlect_api.dart' as api;

extension OutfitRailsResponseMapper on api.OutfitRailsResponse {
  OutfitRails toDomain() => OutfitRails(
    outfitId: outfitId,
    rails: [for (final rail in rails) ?rail.toDomain()],
  );
}

extension RailResponseMapper on api.RailResponse {
  Rail? toDomain() {
    final role = garmentRoleFromWire(this.role.toJson());
    if (role == null) {
      return null;
    }
    return Rail(
      role: role,
      itemId: itemId,
      current: current?.toDomain(),
      removable: removable,
      alternatives: alternatives.toDomain(),
    );
  }
}

extension AlternativeCandidateResponseListMapper
    on List<api.AlternativeCandidateResponse> {
  List<Alternative> toDomain() => [
    for (final candidate in this)
      Alternative(
        productId: candidate.productId,
        productName: candidate.productDisplayName,
        imageUrl: imageUriOf(candidate.imageUrl),
        basePrice: candidate.basePrice.toDouble(),
      ),
  ];
}
