import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/outfit/domain/models/look_summary.dart';
import 'package:sewlect/features/outfit/domain/models/product_detail.dart';

part 'outfit_look.freezed.dart';

@freezed
sealed class PieceFacts with _$PieceFacts {
  const factory loading() = PieceFactsLoading;

  const factory loaded(ProductDetail detail) = PieceFactsLoaded;

  const factory failed() = PieceFactsFailed;
}

@freezed
abstract class OutfitLook with _$OutfitLook {
  const factory({
    required Map<String, PieceFacts> pieces,
    required LookSummary summary,
  }) = _OutfitLook;

  const new _();

  bool get loading => pieces.values.any((facts) => facts is PieceFactsLoading);

  bool get failed => pieces.values.every((facts) => facts is PieceFactsFailed);
}
