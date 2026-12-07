// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ranked_option_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RankedOptionResponse _$RankedOptionResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['value', 'probability'],
    disallowNullValues: const ['value', 'probability'],
  );
  return RankedOptionResponse(
    value: json['value'] as String,
    probability: json['probability'] as num,
    additionalProperties:
        RankedOptionResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : RankedOptionResponse._readExtras(
            RankedOptionResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RankedOptionResponseToJson(
  RankedOptionResponse instance,
) => <String, dynamic>{
  'value': instance.value,
  'probability': instance.probability,
};
