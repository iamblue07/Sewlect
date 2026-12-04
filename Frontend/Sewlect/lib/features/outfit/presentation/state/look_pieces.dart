import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/outfit/domain/models/outfit.dart';

part 'look_pieces.freezed.dart';

@freezed
abstract class LookPieces with _$LookPieces {
  const factory(List<String> productIds) = _LookPieces;

  factory of(Outfit outfit) =>
      LookPieces([for (final item in outfit.itemsHeadToToe) item.productId]);
}
