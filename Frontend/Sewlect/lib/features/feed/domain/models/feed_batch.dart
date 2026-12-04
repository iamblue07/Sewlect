import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/feed/domain/models/feed_item.dart';

part 'feed_batch.freezed.dart';

@freezed
abstract class FeedBatch with _$FeedBatch {
  const factory({required List<FeedItem> items, String? nextCursor}) =
      _FeedBatch;
}
