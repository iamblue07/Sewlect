// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_style_tag_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductStyleTagResponse _$ProductStyleTagResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'name'],
    disallowNullValues: const ['id', 'name'],
  );
  return ProductStyleTagResponse(
    id: json['id'] as String,
    name: json['name'] as String,
    additionalProperties:
        ProductStyleTagResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : ProductStyleTagResponse._readExtras(
            ProductStyleTagResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ProductStyleTagResponseToJson(
  ProductStyleTagResponse instance,
) => <String, dynamic>{'id': instance.id, 'name': instance.name};
