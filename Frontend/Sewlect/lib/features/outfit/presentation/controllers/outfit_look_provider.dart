import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/features/outfit/domain/models/look_summary.dart';
import 'package:sewlect/features/outfit/presentation/controllers/product_detail_provider.dart';
import 'package:sewlect/features/outfit/presentation/state/look_pieces.dart';
import 'package:sewlect/features/outfit/presentation/state/outfit_look.dart';

part 'outfit_look_provider.g.dart';

@riverpod
OutfitLook outfitLook(Ref ref, LookPieces pieces) {
  final facts = <String, PieceFacts>{
    for (final productId in pieces.productIds)
      productId: switch (ref.watch(productDetailProvider(productId))) {
        AsyncValue(:final value?) => PieceFacts.loaded(value),
        AsyncValue(isLoading: true) => const PieceFacts.loading(),
        _ => const PieceFacts.failed(),
      },
  };
  return OutfitLook(
    pieces: facts,
    summary: LookSummary.of([
      for (final productId in pieces.productIds)
        if (facts[productId] case PieceFactsLoaded(:final detail)) detail,
    ]),
  );
}
