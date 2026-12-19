// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feed_item_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FeedItemResponse _$FeedItemResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'outfitId',
      'compatibilityBreakdown',
      'rankScore',
      'totalPrice',
      'items',
      'engagement',
      'source',
    ],
    disallowNullValues: const [
      'outfitId',
      'compatibilityBreakdown',
      'rankScore',
      'totalPrice',
      'items',
      'engagement',
      'source',
    ],
  );
  return FeedItemResponse(
    outfitId: json['outfitId'] as String,
    compatibilityBreakdown: CompatibilityBreakdownResponse.fromJson(
      json['compatibilityBreakdown'] as Map<String, dynamic>,
    ),
    rankScore: json['rankScore'] as num,
    totalPrice: json['totalPrice'] as num,
    items: (json['items'] as List<dynamic>)
        .map((e) => FeedOutfitItemResponse.fromJson(e as Map<String, dynamic>))
        .toList(),
    engagement: OutfitEngagement.fromJson(
      json['engagement'] as Map<String, dynamic>,
    ),
    source: FeedItemResponse._read_source(json['source']),
    additionalProperties:
        FeedItemResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : FeedItemResponse._readExtras(
            FeedItemResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$FeedItemResponseToJson(FeedItemResponse instance) =>
    <String, dynamic>{
      'outfitId': instance.outfitId,
      'compatibilityBreakdown': instance.compatibilityBreakdown.toJson(),
      'rankScore': instance.rankScore,
      'totalPrice': instance.totalPrice,
      'items': instance.items.map((e) => e.toJson()).toList(),
      'engagement': instance.engagement.toJson(),
      'source': ?FeedItemResponse._write_source(instance.source),
    };
