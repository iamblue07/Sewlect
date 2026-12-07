// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_outfit_item_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicOutfitItemResponse _$PublicOutfitItemResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['productId', 'basePrice', 'slot', 'available'],
    disallowNullValues: const ['productId', 'basePrice', 'slot', 'available'],
  );
  return PublicOutfitItemResponse(
    productId: json['productId'] as String,
    productDisplayName: json['productDisplayName'] as String?,
    imageUrl: json['imageUrl'] as String?,
    basePrice: json['basePrice'] as num,
    slot: PublicOutfitItemResponse._read_slot(json['slot']),
    available: json['available'] as bool,
    additionalProperties:
        PublicOutfitItemResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : PublicOutfitItemResponse._readExtras(
            PublicOutfitItemResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PublicOutfitItemResponseToJson(
  PublicOutfitItemResponse instance,
) => <String, dynamic>{
  'productId': instance.productId,
  'productDisplayName': ?instance.productDisplayName,
  'imageUrl': ?instance.imageUrl,
  'basePrice': instance.basePrice,
  'slot': ?PublicOutfitItemResponse._write_slot(instance.slot),
  'available': instance.available,
};
