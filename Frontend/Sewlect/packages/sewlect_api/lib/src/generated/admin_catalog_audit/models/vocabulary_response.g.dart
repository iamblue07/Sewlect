// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vocabulary_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VocabularyResponse _$VocabularyResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['attribute', 'values'],
    disallowNullValues: const ['attribute', 'values'],
  );
  return VocabularyResponse(
    attribute: VocabularyResponse._read_attribute(json['attribute']),
    values: (json['values'] as List<dynamic>)
        .map((e) => VocabularyValueResponse.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        VocabularyResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : VocabularyResponse._readExtras(
            VocabularyResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$VocabularyResponseToJson(VocabularyResponse instance) =>
    <String, dynamic>{
      'attribute': ?VocabularyResponse._write_attribute(instance.attribute),
      'values': instance.values.map((e) => e.toJson()).toList(),
    };
