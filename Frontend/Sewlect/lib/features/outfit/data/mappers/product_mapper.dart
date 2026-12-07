import 'package:sewlect/features/outfit/data/mappers/garment_role_wire.dart';
import 'package:sewlect/features/outfit/data/mappers/outfit_mapper.dart';
import 'package:sewlect/features/outfit/domain/models/product_detail.dart';
import 'package:sewlect_api/sewlect_api.dart' as api;

extension ProductDetailResponseMapper on api.ProductDetailResponse {
  ProductDetail toDomain() => ProductDetail(
    productId: productId,
    name: productDisplayName,
    imageUrl: imageUriOf(imageUrl),
    basePrice: basePrice?.toDouble(),
    currency: currency,
    role: garmentRoleFromWire(garmentRole?.toJson()),
    articleType: articleType,
    colours: _distinct([baseColour, primaryColor, secondaryColor]),
    fit: fit,
    silhouette: silhouette,
    pattern: pattern,
    material: materialGuess,
    formality: formality,
    occasion: occasion,
    season: season,
    description: description,
    styleTags: [for (final tag in styleTags) tag.name],
    available: available,
  );
}

List<String> _distinct(List<String?> values) => [
  for (final value in {
    for (final value in values)
      if (value != null && value.trim().isNotEmpty) value.trim(),
  })
    value,
];
