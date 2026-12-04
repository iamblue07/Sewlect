import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/outfit/outfit.dart';

part 'feed_item.freezed.dart';

@freezed
abstract class FeedItem with _$FeedItem {
  const factory({required Outfit outfit, required double rankScore}) =
      _FeedItem;
}
