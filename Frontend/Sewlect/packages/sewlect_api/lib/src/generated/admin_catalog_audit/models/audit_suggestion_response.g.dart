// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audit_suggestion_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuditSuggestionResponse _$AuditSuggestionResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'attribute',
      'suggested',
      'confidence',
      'differsFromCurrent',
      'top',
    ],
    disallowNullValues: const [
      'attribute',
      'suggested',
      'confidence',
      'differsFromCurrent',
      'top',
    ],
  );
  return AuditSuggestionResponse(
    attribute: AuditSuggestionResponse._read_attribute(json['attribute']),
    current: json['current'] as String?,
    suggested: json['suggested'] as String,
    confidence: json['confidence'] as num,
    currentProbability: json['currentProbability'] as num?,
    differsFromCurrent: json['differsFromCurrent'] as bool,
    top: (json['top'] as List<dynamic>)
        .map((e) => RankedOptionResponse.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        AuditSuggestionResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : AuditSuggestionResponse._readExtras(
            AuditSuggestionResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AuditSuggestionResponseToJson(
  AuditSuggestionResponse instance,
) => <String, dynamic>{
  'attribute': ?AuditSuggestionResponse._write_attribute(instance.attribute),
  'current': ?instance.current,
  'suggested': instance.suggested,
  'confidence': instance.confidence,
  'currentProbability': ?instance.currentProbability,
  'differsFromCurrent': instance.differsFromCurrent,
  'top': instance.top.map((e) => e.toJson()).toList(),
};
