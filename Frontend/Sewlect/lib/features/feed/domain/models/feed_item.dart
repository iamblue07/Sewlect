import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/feed/domain/enums/feed_source.dart';
import 'package:sewlect/features/outfit/outfit.dart';

part 'feed_item.freezed.dart';

@freezed
abstract class FeedItem with _$FeedItem {
  const factory({
    required Outfit outfit,
    required double rankScore,

    /// Where the outfit came from. Null for a search result, which reuses the
    /// card but has no source.
    FeedSource? source,
  }) = _FeedItem;
}
