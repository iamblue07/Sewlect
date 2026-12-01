// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'compatibility_breakdown_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CompatibilityBreakdownResponse _$CompatibilityBreakdownResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'colorScore',
      'layeringScore',
      'structuredScore',
      'embeddingScore',
    ],
    disallowNullValues: const [
      'colorScore',
      'layeringScore',
      'structuredScore',
      'embeddingScore',
    ],
  );
  return CompatibilityBreakdownResponse(
    colorScore: json['colorScore'] as num,
    layeringScore: json['layeringScore'] as num,
    structuredScore: json['structuredScore'] as num,
    embeddingScore: json['embeddingScore'] as num,
    finalScore: json['finalScore'] as num?,
    additionalProperties:
        CompatibilityBreakdownResponse._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : CompatibilityBreakdownResponse._readExtras(
            CompatibilityBreakdownResponse._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$CompatibilityBreakdownResponseToJson(
  CompatibilityBreakdownResponse instance,
) => <String, dynamic>{
  'colorScore': instance.colorScore,
  'layeringScore': instance.layeringScore,
  'structuredScore': instance.structuredScore,
  'embeddingScore': instance.embeddingScore,
  'finalScore': ?instance.finalScore,
};
