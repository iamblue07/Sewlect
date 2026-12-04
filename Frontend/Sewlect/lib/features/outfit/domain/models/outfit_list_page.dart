import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/outfit/domain/models/outfit.dart';

part 'outfit_list_page.freezed.dart';

@freezed
abstract class OutfitListPage with _$OutfitListPage {
  const factory({
    required List<Outfit> outfits,
    required int pageIndex,
    required int totalCount,
    required bool hasMore,
  }) = _OutfitListPage;
}
