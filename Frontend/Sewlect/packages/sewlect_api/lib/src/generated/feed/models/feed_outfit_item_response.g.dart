// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feed_outfit_item_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FeedOutfitItemResponse _$FeedOutfitItemResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'itemId',
      'productId',
      'basePrice',
      'slot',
      'removable',
      'available',
    ],
    disallowNullValues: const [
      'itemId',
      'productId',
      'basePrice',
      'slot',
      'removable',
      'available',
    ],
  );
  return FeedOutfitItemResponse(
    itemId: json['itemId'] as String,
    productId: json['productId'] as String,
    productDisplayName: json['productDisplayName'] as String?,
    imageUrl: json['imageUrl'] as String?,
    basePrice: json['basePrice'] as num,
    slot: FeedOutfitItemResponse._read_slot(json['slot']),
    removable: json['removable'] as bool,
    available: json['available'] as bool,
    additionalProperties:
        FeedOutfitItemResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : FeedOutfitItemResponse._readExtras(
            FeedOutfitItemResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$FeedOutfitItemResponseToJson(
  FeedOutfitItemResponse instance,
) => <String, dynamic>{
  'itemId': instance.itemId,
  'productId': instance.productId,
  'productDisplayName': ?instance.productDisplayName,
  'imageUrl': ?instance.imageUrl,
  'basePrice': instance.basePrice,
  'slot': ?FeedOutfitItemResponse._write_slot(instance.slot),
  'removable': instance.removable,
  'available': instance.available,
};
