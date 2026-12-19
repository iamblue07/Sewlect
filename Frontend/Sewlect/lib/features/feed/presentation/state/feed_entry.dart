import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/feed/domain/enums/feed_source.dart';
import 'package:sewlect/features/feed/presentation/state/grid_variant.dart';
import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

part 'feed_entry.freezed.dart';

@freezed
abstract class FeedEntry with _$FeedEntry {
  const factory({
    required Outfit outfit,
    required GridVariant variant,

    /// Where the outfit came from. Null in search results and lists.
    FeedSource? source,
  }) = _FeedEntry;

  const new _();

  static const minPieces = 3;
  static const maxPieces = 5;

  int get layoutBucket => outfit.items.length.clamp(minPieces, maxPieces);

  OutfitGridLayout get layout {
    final first = variant == GridVariant.a;
    return switch (layoutBucket) {
      3 => first ? OutfitGridLayout.hero3 : OutfitGridLayout.stack3,
      4 => first ? OutfitGridLayout.hero4 : OutfitGridLayout.split4,
      _ => first ? OutfitGridLayout.cascade5 : OutfitGridLayout.ladder5,
    };
  }
}
