// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_detail_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductDetailResponse _$ProductDetailResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['productId', 'styleTags', 'available'],
    disallowNullValues: const ['productId', 'styleTags', 'available'],
  );
  return ProductDetailResponse(
    productId: json['productId'] as String,
    productDisplayName: json['productDisplayName'] as String?,
    imageUrl: json['imageUrl'] as String?,
    basePrice: json['basePrice'] as num?,
    currency: json['currency'] as String?,
    garmentRole: ProductDetailResponse._read_garmentRole(json['garmentRole']),
    articleType: json['articleType'] as String?,
    gender: json['gender'] as String?,
    baseColour: json['baseColour'] as String?,
    primaryColor: json['primaryColor'] as String?,
    secondaryColor: json['secondaryColor'] as String?,
    fit: json['fit'] as String?,
    silhouette: json['silhouette'] as String?,
    pattern: json['pattern'] as String?,
    materialGuess: json['materialGuess'] as String?,
    formality: json['formality'] as String?,
    occasion: json['occasion'] as String?,
    season: json['season'] as String?,
    usage: json['usage'] as String?,
    description: json['description'] as String?,
    styleTags: (json['styleTags'] as List<dynamic>)
        .map((e) => ProductStyleTagResponse.fromJson(e as Map<String, dynamic>))
        .toList(),
    available: json['available'] as bool,
    warmth: ProductDetailResponse._read_warmth(json['warmth']),
    formalityLevel: ProductDetailResponse._read_formalityLevel(
      json['formalityLevel'],
    ),
    tradition: ProductDetailResponse._read_tradition(json['tradition']),
    patternLevel: ProductDetailResponse._read_patternLevel(
      json['patternLevel'],
    ),
    layerType: ProductDetailResponse._read_layerType(json['layerType']),
    garmentLength: ProductDetailResponse._read_garmentLength(
      json['garmentLength'],
    ),
    additionalProperties:
        ProductDetailResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : ProductDetailResponse._readExtras(
            ProductDetailResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ProductDetailResponseToJson(
  ProductDetailResponse instance,
) => <String, dynamic>{
  'productId': instance.productId,
  'productDisplayName': ?instance.productDisplayName,
  'imageUrl': ?instance.imageUrl,
  'basePrice': ?instance.basePrice,
  'currency': ?instance.currency,
  'garmentRole': ?ProductDetailResponse._write_garmentRole(
    instance.garmentRole,
  ),
  'articleType': ?instance.articleType,
  'gender': ?instance.gender,
  'baseColour': ?instance.baseColour,
  'primaryColor': ?instance.primaryColor,
  'secondaryColor': ?instance.secondaryColor,
  'fit': ?instance.fit,
  'silhouette': ?instance.silhouette,
  'pattern': ?instance.pattern,
  'materialGuess': ?instance.materialGuess,
  'formality': ?instance.formality,
  'occasion': ?instance.occasion,
  'season': ?instance.season,
  'usage': ?instance.usage,
  'description': ?instance.description,
  'styleTags': instance.styleTags.map((e) => e.toJson()).toList(),
  'available': instance.available,
  'warmth': ?ProductDetailResponse._write_warmth(instance.warmth),
  'formalityLevel': ?ProductDetailResponse._write_formalityLevel(
    instance.formalityLevel,
  ),
  'tradition': ?ProductDetailResponse._write_tradition(instance.tradition),
  'patternLevel': ?ProductDetailResponse._write_patternLevel(
    instance.patternLevel,
  ),
  'layerType': ?ProductDetailResponse._write_layerType(instance.layerType),
  'garmentLength': ?ProductDetailResponse._write_garmentLength(
    instance.garmentLength,
  ),
};
