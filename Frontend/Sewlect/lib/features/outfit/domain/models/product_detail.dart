import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/outfit/domain/enums/garment_role.dart';

part 'product_detail.freezed.dart';

@freezed
abstract class ProductDetail with _$ProductDetail {
  const factory({
    required String productId,
    required List<String> colours,
    required List<String> styleTags,
    @Default(true) bool available,
    String? name,
    Uri? imageUrl,
    double? basePrice,
    String? currency,
    GarmentRole? role,
    String? articleType,
    String? fit,
    String? silhouette,
    String? pattern,
    String? material,
    String? formality,
    String? occasion,
    String? season,
    String? description,
  }) = _ProductDetail;
}
