// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'outfit_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OutfitResponse _$OutfitResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'outfitId',
      'compatibilityBreakdown',
      'totalPrice',
      'items',
      'engagement',
    ],
    disallowNullValues: const [
      'outfitId',
      'compatibilityBreakdown',
      'totalPrice',
      'items',
      'engagement',
    ],
  );
  return OutfitResponse(
    outfitId: json['outfitId'] as String,
    compatibilityBreakdown: CompatibilityScoreBreakdown.fromJson(
      json['compatibilityBreakdown'] as Map<String, dynamic>,
    ),
    totalPrice: json['totalPrice'] as num,
    items: (json['items'] as List<dynamic>)
        .map((e) => OutfitItemView.fromJson(e as Map<String, dynamic>))
        .toList(),
    engagement: OutfitEngagement.fromJson(
      json['engagement'] as Map<String, dynamic>,
    ),
    additionalProperties:
        OutfitResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : OutfitResponse._readExtras(
            OutfitResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$OutfitResponseToJson(OutfitResponse instance) =>
    <String, dynamic>{
      'outfitId': instance.outfitId,
      'compatibilityBreakdown': instance.compatibilityBreakdown.toJson(),
      'totalPrice': instance.totalPrice,
      'items': instance.items.map((e) => e.toJson()).toList(),
      'engagement': instance.engagement.toJson(),
    };
