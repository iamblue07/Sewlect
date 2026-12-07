// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vocabulary_value_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VocabularyValueResponse _$VocabularyValueResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['value', 'frequency'],
    disallowNullValues: const ['value', 'frequency'],
  );
  return VocabularyValueResponse(
    value: json['value'] as String,
    frequency: VocabularyValueResponse._read_frequency(json['frequency']),
    additionalProperties:
        VocabularyValueResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : VocabularyValueResponse._readExtras(
            VocabularyValueResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$VocabularyValueResponseToJson(
  VocabularyValueResponse instance,
) => <String, dynamic>{
  'value': instance.value,
  'frequency': ?VocabularyValueResponse._write_frequency(instance.frequency),
};
