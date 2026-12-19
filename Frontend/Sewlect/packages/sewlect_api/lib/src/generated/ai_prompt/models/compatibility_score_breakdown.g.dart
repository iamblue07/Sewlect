// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'compatibility_score_breakdown.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CompatibilityScoreBreakdown _$CompatibilityScoreBreakdownFromJson(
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
  return CompatibilityScoreBreakdown(
    colorScore: json['colorScore'] as num,
    formalityScore: json['formalityScore'] as num?,
    patternScore: json['patternScore'] as num?,
    layeringScore: json['layeringScore'] as num,
    structuredScore: json['structuredScore'] as num,
    embeddingScore: json['embeddingScore'] as num,
    finalScore: json['finalScore'] as num?,
    additionalProperties:
        CompatibilityScoreBreakdown._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : CompatibilityScoreBreakdown._readExtras(
            CompatibilityScoreBreakdown._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CompatibilityScoreBreakdownToJson(
  CompatibilityScoreBreakdown instance,
) => <String, dynamic>{
  'colorScore': instance.colorScore,
  'formalityScore': ?instance.formalityScore,
  'patternScore': ?instance.patternScore,
  'layeringScore': instance.layeringScore,
  'structuredScore': instance.structuredScore,
  'embeddingScore': instance.embeddingScore,
  'finalScore': ?instance.finalScore,
};
