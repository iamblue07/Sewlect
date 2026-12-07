// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_type_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

JobTypeResponse _$JobTypeResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['type', 'labelKey', 'conflictGroup', 'parameters'],
    disallowNullValues: const [
      'type',
      'labelKey',
      'conflictGroup',
      'parameters',
    ],
  );
  return JobTypeResponse(
    type: json['type'] as String,
    labelKey: json['labelKey'] as String,
    conflictGroup: json['conflictGroup'] as String,
    parameters: (json['parameters'] as List<dynamic>)
        .map((e) => e as String)
        .toList(),
    additionalProperties:
        JobTypeResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : JobTypeResponse._readExtras(
            JobTypeResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$JobTypeResponseToJson(JobTypeResponse instance) =>
    <String, dynamic>{
      'type': instance.type,
      'labelKey': instance.labelKey,
      'conflictGroup': instance.conflictGroup,
      'parameters': instance.parameters,
    };
