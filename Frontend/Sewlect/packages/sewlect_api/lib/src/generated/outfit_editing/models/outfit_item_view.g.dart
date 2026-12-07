// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'outfit_item_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OutfitItemView _$OutfitItemViewFromJson(Map<String, dynamic> json) {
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
  return OutfitItemView(
    itemId: json['itemId'] as String,
    productId: json['productId'] as String,
    productDisplayName: json['productDisplayName'] as String?,
    imageUrl: json['imageUrl'] as String?,
    basePrice: json['basePrice'] as num,
    slot: OutfitItemView._read_slot(json['slot']),
    removable: json['removable'] as bool,
    available: json['available'] as bool,
    additionalProperties:
        OutfitItemView._extras(json, 'additionalProperties') == null
        ? const {}
        : OutfitItemView._readExtras(
            OutfitItemView._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$OutfitItemViewToJson(OutfitItemView instance) =>
    <String, dynamic>{
      'itemId': instance.itemId,
      'productId': instance.productId,
      'productDisplayName': ?instance.productDisplayName,
      'imageUrl': ?instance.imageUrl,
      'basePrice': instance.basePrice,
      'slot': ?OutfitItemView._write_slot(instance.slot),
      'removable': instance.removable,
      'available': instance.available,
    };
