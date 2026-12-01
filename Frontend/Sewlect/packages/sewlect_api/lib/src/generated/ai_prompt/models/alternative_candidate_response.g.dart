// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alternative_candidate_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AlternativeCandidateResponse _$AlternativeCandidateResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['productId', 'basePrice', 'projectedBreakdown'],
    disallowNullValues: const ['productId', 'basePrice', 'projectedBreakdown'],
  );
  return AlternativeCandidateResponse(
    productId: json['productId'] as String,
    productDisplayName: json['productDisplayName'] as String?,
    imageUrl: json['imageUrl'] as String?,
    basePrice: json['basePrice'] as num,
    projectedBreakdown: CompatibilityScoreBreakdown.fromJson(
      json['projectedBreakdown'] as Map<String, dynamic>,
    ),
    additionalProperties:
        AlternativeCandidateResponse._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : AlternativeCandidateResponse._readExtras(
            AlternativeCandidateResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AlternativeCandidateResponseToJson(
  AlternativeCandidateResponse instance,
) => <String, dynamic>{
  'productId': instance.productId,
  'productDisplayName': ?instance.productDisplayName,
  'imageUrl': ?instance.imageUrl,
  'basePrice': instance.basePrice,
  'projectedBreakdown': instance.projectedBreakdown.toJson(),
};
