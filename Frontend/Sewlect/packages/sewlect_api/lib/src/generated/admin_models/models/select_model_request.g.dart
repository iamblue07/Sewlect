// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'select_model_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SelectModelRequest _$SelectModelRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['model'],
    disallowNullValues: const ['model'],
  );
  return SelectModelRequest(
    model: json['model'] as String,
    additionalProperties:
        SelectModelRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : SelectModelRequest._readExtras(
            SelectModelRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$SelectModelRequestToJson(SelectModelRequest instance) =>
    <String, dynamic>{'model': instance.model};
