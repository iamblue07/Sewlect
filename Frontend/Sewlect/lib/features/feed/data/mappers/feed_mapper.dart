import 'package:sewlect/features/feed/domain/enums/feed_source.dart';
import 'package:sewlect/features/feed/domain/models/feed_batch.dart';
import 'package:sewlect/features/feed/domain/models/feed_item.dart';
import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect/features/social/social.dart';
import 'package:sewlect_api/sewlect_api.dart' as api;

extension FeedResponseMapper on api.FeedResponse {
  FeedBatch toDomain() => FeedBatch(
    items: [for (final item in items) item.toDomain()],
    nextCursor: nextCursor,
  );
}

extension FeedItemResponseMapper on api.FeedItemResponse {
  FeedItem toDomain() => FeedItem(
    rankScore: rankScore.toDouble(),
    source: source.toDomain(),
    outfit: Outfit(
      outfitId: outfitId,
      score: compatibilityBreakdown.toDomain(),
      totalPrice: totalPrice.toDouble(),
      items: [for (final item in items) ?item.toDomain()],
      engagement: Engagement(
        likeCount: engagement.likeCount,
        likedByViewer: engagement.likedByViewer,
        savedByViewer: engagement.savedByViewer,
      ),
    ),
  );
}

extension FeedSourceMapper on api.FeedSource {
  /// A value this app doesn't know is shown as "For you", so a source the
  /// server adds later doesn't break the feed.
  FeedSource toDomain() => switch (this) {
    api.FeedSourceKnown(:final value) => switch (value) {
      api.FeedSourceValue.forYou => FeedSource.forYou,
      api.FeedSourceValue.newStyles => FeedSource.newStyles,
      api.FeedSourceValue.likedByOthers => FeedSource.likedByOthers,
    },
    api.FeedSourceUnknown() => FeedSource.forYou,
  };
}

extension CompatibilityBreakdownResponseMapper
    on api.CompatibilityBreakdownResponse {
  ScoreBreakdown toDomain() => ScoreBreakdown(
    colorScore: colorScore.toDouble(),
    layeringScore: layeringScore.toDouble(),
    structuredScore: structuredScore.toDouble(),
    embeddingScore: embeddingScore.toDouble(),
    finalScore: finalScore?.toDouble(),
  );
}

extension FeedOutfitItemResponseMapper on api.FeedOutfitItemResponse {
  OutfitItem? toDomain() {
    final role = switch (slot) {
      api.FeedOutfitItemResponseSlotKnown(:final value) => switch (value) {
        api.FeedOutfitItemResponseSlotValue.top => GarmentRole.top,
        api.FeedOutfitItemResponseSlotValue.bottom => GarmentRole.bottom,
        api.FeedOutfitItemResponseSlotValue.fullBody => GarmentRole.fullBody,
        api.FeedOutfitItemResponseSlotValue.footwear => GarmentRole.footwear,
        api.FeedOutfitItemResponseSlotValue.outerwear => GarmentRole.outerwear,
        api.FeedOutfitItemResponseSlotValue.accessory => GarmentRole.accessory,
      },
      api.FeedOutfitItemResponseSlotUnknown() => null,
    };
    if (role == null) {
      return null;
    }
    return OutfitItem(
      itemId: itemId,
      productId: productId,
      productName: productDisplayName,
      imageUrl: switch (imageUrl) {
        final url? when url.isNotEmpty => Uri.tryParse(url),
        _ => null,
      },
      basePrice: basePrice.toDouble(),
      role: role,
      removable: removable,
      available: available,
    );
  }
}
