// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_outfit_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicOutfitResponse _$PublicOutfitResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['outfitId', 'totalPrice', 'likeCount', 'items'],
    disallowNullValues: const ['outfitId', 'totalPrice', 'likeCount', 'items'],
  );
  return PublicOutfitResponse(
    outfitId: json['outfitId'] as String,
    totalPrice: json['totalPrice'] as num,
    likeCount: PublicOutfitResponse._read_likeCount(json['likeCount']),
    items: (json['items'] as List<dynamic>)
        .map(
          (e) => PublicOutfitItemResponse.fromJson(e as Map<String, dynamic>),
        )
        .toList(),
    additionalProperties:
        PublicOutfitResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : PublicOutfitResponse._readExtras(
            PublicOutfitResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PublicOutfitResponseToJson(
  PublicOutfitResponse instance,
) => <String, dynamic>{
  'outfitId': instance.outfitId,
  'totalPrice': instance.totalPrice,
  'likeCount': ?PublicOutfitResponse._write_likeCount(instance.likeCount),
  'items': instance.items.map((e) => e.toJson()).toList(),
};
