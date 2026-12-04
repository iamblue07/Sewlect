import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect/features/stylist/domain/enums/search_status.dart';

part 'stylist_search.freezed.dart';

@freezed
abstract class StylistSearch with _$StylistSearch {
  const factory({
    required String id,
    required int position,
    required String title,
    required bool forSomeoneElse,
    required SearchStatus status,
    required List<Outfit> outfits,
  }) = _StylistSearch;
}
