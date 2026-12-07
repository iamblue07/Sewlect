import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/outfit/domain/enums/garment_role.dart';

part 'piece_target.freezed.dart';

enum PieceAction { swapIn, addToOutfit, remove, none }

@freezed
abstract class PieceTarget with _$PieceTarget {
  const factory({
    required String productId,
    required GarmentRole role,
    required PieceAction action,
    required double basePrice,
    @Default(true) bool available,
    String? itemId,
    String? productName,
    Uri? imageUrl,
  }) = _PieceTarget;
}
