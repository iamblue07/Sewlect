import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/outfit/outfit.dart';

part 'feed_search_result.freezed.dart';

@freezed
abstract class FeedSearchResult with _$FeedSearchResult {
  const factory({required List<Outfit> outfits, required bool fallback}) =
      _FeedSearchResult;
}
