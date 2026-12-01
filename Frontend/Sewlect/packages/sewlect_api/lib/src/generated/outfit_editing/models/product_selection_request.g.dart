// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_selection_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductSelectionRequest _$ProductSelectionRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['productId'],
    disallowNullValues: const ['productId'],
  );
  return ProductSelectionRequest(
    productId: json['productId'] as String,
    additionalProperties:
        ProductSelectionRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : ProductSelectionRequest._readExtras(
            ProductSelectionRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ProductSelectionRequestToJson(
  ProductSelectionRequest instance,
) => <String, dynamic>{'productId': instance.productId};
