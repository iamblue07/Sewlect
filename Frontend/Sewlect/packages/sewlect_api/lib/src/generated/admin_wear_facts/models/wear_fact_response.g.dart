// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wear_fact_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WearFactResponse _$WearFactResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['attribute', 'options'],
    disallowNullValues: const ['attribute', 'options'],
  );
  return WearFactResponse(
    attribute: WearFactResponse._read_attribute(json['attribute']),
    value: json['value'] as String?,
    source: WearFactResponse._read_source(json['source']),
    confidence: json['confidence'] as num?,
    options: (json['options'] as List<dynamic>)
        .map((e) => e as String)
        .toList(),
    additionalProperties:
        WearFactResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : WearFactResponse._readExtras(
            WearFactResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$WearFactResponseToJson(WearFactResponse instance) =>
    <String, dynamic>{
      'attribute': ?WearFactResponse._write_attribute(instance.attribute),
      'value': ?instance.value,
      'source': ?WearFactResponse._write_source(instance.source),
      'confidence': ?instance.confidence,
      'options': instance.options,
    };
