import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/features/feed/data/mappers/feed_mapper.dart';
import 'package:sewlect/features/feed/feed.dart';
import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect/features/social/social.dart';
import 'package:sewlect_api/sewlect_api.dart' as api;

void main() {
  api.FeedOutfitItemResponse itemOf(
    api.FeedOutfitItemResponseSlot slot, {
    String id = 'p1',
    String? name = 'Linen shirt',
    String? imageUrl = 'https://img.test/p1.jpg',
    bool removable = false,
    bool available = true,
  }) => api.FeedOutfitItemResponse(
    itemId: 'item-$id',
    productId: id,
    productDisplayName: name,
    imageUrl: imageUrl,
    basePrice: 39.9,
    slot: slot,
    removable: removable,
    available: available,
  );

  api.FeedItemResponse feedItemOf(
    List<api.FeedOutfitItemResponse> items, {
    num? finalScore = 0.884,
    api.FeedSource source = api.FeedSource.forYou,
  }) => api.FeedItemResponse(
    outfitId: 'outfit-1',
    source: source,
    compatibilityBreakdown: api.CompatibilityBreakdownResponse(
      colorScore: 0.9,
      layeringScore: 0.8,
      structuredScore: 0.7,
      embeddingScore: 0.6,
      finalScore: finalScore,
    ),
    rankScore: 1.25,
    totalPrice: 187.5,
    items: items,
    engagement: const api.OutfitEngagement(
      likeCount: 7,
      likedByViewer: true,
      savedByViewer: false,
    ),
  );

  test('a feed item maps every field', () {
    final item = feedItemOf([
      itemOf(api.FeedOutfitItemResponseSlot.outerwear, removable: true),
    ]).toDomain();

    expect(item.rankScore, 1.25);
    final outfit = item.outfit;
    expect(outfit.outfitId, 'outfit-1');
    expect(outfit.totalPrice, 187.5);
    expect(outfit.score.colorScore, 0.9);
    expect(outfit.score.layeringScore, 0.8);
    expect(outfit.score.structuredScore, 0.7);
    expect(outfit.score.embeddingScore, 0.6);
    expect(outfit.score.finalScore, 0.884);
    expect(outfit.matchPercent, 88);
    expect(
      outfit.engagement,
      const Engagement(likeCount: 7, likedByViewer: true, savedByViewer: false),
    );
    expect(
      outfit.items.single,
      isA<OutfitItem>()
          .having((item) => item.itemId, 'itemId', 'item-p1')
          .having((item) => item.productId, 'productId', 'p1')
          .having((item) => item.productName, 'productName', 'Linen shirt')
          .having(
            (item) => item.imageUrl,
            'imageUrl',
            Uri.parse('https://img.test/p1.jpg'),
          )
          .having((item) => item.basePrice, 'basePrice', 39.9)
          .having((item) => item.role, 'role', GarmentRole.outerwear)
          .having((item) => item.removable, 'removable', isTrue)
          .having((item) => item.available, 'available', isTrue),
    );
  });

  test('every source maps to its own', () {
    final sources = {
      api.FeedSource.forYou: FeedSource.forYou,
      api.FeedSource.newStyles: FeedSource.newStyles,
      api.FeedSource.likedByOthers: FeedSource.likedByOthers,
    };

    for (final MapEntry(key: wire, value: source) in sources.entries) {
      final item = feedItemOf([
        itemOf(api.FeedOutfitItemResponseSlot.top),
      ], source: wire).toDomain();
      expect(item.source, source, reason: '$wire');
    }
  });

  test('an unknown source counts as for you', () {
    final item = feedItemOf([
      itemOf(api.FeedOutfitItemResponseSlot.top),
    ], source: const api.FeedSourceUnknown('TRENDING')).toDomain();

    expect(item.source, FeedSource.forYou);
  });

  test('a retired product maps to an unavailable item', () {
    final item = itemOf(
      api.FeedOutfitItemResponseSlot.top,
      available: false,
    ).toDomain();

    expect(item?.available, isFalse);
  });

  test('a null final score means no match', () {
    final item = feedItemOf([
      itemOf(api.FeedOutfitItemResponseSlot.top),
    ], finalScore: null).toDomain();

    expect(item.outfit.score.finalScore, isNull);
    expect(item.outfit.matchPercent, isNull);
  });

  test('every slot maps to its role', () {
    final slots = {
      api.FeedOutfitItemResponseSlot.top: GarmentRole.top,
      api.FeedOutfitItemResponseSlot.bottom: GarmentRole.bottom,
      api.FeedOutfitItemResponseSlot.fullBody: GarmentRole.fullBody,
      api.FeedOutfitItemResponseSlot.footwear: GarmentRole.footwear,
      api.FeedOutfitItemResponseSlot.outerwear: GarmentRole.outerwear,
      api.FeedOutfitItemResponseSlot.accessory: GarmentRole.accessory,
    };

    for (final MapEntry(key: slot, value: role) in slots.entries) {
      expect(itemOf(slot).toDomain()?.role, role, reason: '$slot');
    }
  });

  test('an unknown slot is dropped and the rest is kept', () {
    final item = feedItemOf([
      itemOf(api.FeedOutfitItemResponseSlot.top, id: 'a'),
      itemOf(const api.FeedOutfitItemResponseSlotUnknown('SCARF'), id: 'b'),
      itemOf(api.FeedOutfitItemResponseSlot.bottom, id: 'c'),
    ]).toDomain();

    expect([for (final item in item.outfit.items) item.productId], ['a', 'c']);
  });

  test('a missing or blank image url becomes null', () {
    expect(
      itemOf(
        api.FeedOutfitItemResponseSlot.top,
        imageUrl: null,
      ).toDomain()?.imageUrl,
      isNull,
    );
    expect(
      itemOf(
        api.FeedOutfitItemResponseSlot.top,
        imageUrl: '',
      ).toDomain()?.imageUrl,
      isNull,
    );
  });

  test('a page maps its items and cursor', () {
    final batch = api.FeedResponse(
      items: [
        feedItemOf([itemOf(api.FeedOutfitItemResponseSlot.top)]),
      ],
      nextCursor: 'next',
    ).toDomain();

    expect(batch.items, hasLength(1));
    expect(batch.nextCursor, 'next');
    expect(const api.FeedResponse(items: []).toDomain().nextCursor, isNull);
  });
}
