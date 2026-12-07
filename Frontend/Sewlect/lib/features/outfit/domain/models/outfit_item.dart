import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/outfit/domain/enums/garment_role.dart';

part 'outfit_item.freezed.dart';

@freezed
abstract class OutfitItem with _$OutfitItem {
  const factory({
    required String itemId,
    required String productId,
    required double basePrice,
    required GarmentRole role,
    required bool removable,
    @Default(true) bool available,
    String? productName,
    Uri? imageUrl,
  }) = _OutfitItem;
}
