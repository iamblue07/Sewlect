// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'field_change_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FieldChangeResponse _$FieldChangeResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['field'],
    disallowNullValues: const ['field'],
  );
  return FieldChangeResponse(
    field: FieldChangeResponse._read_field(json['field']),
    before: json['before'] as String?,
    after: json['after'] as String?,
    source: FieldChangeResponse._read_source(json['source']),
    additionalProperties:
        FieldChangeResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : FieldChangeResponse._readExtras(
            FieldChangeResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$FieldChangeResponseToJson(
  FieldChangeResponse instance,
) => <String, dynamic>{
  'field': ?FieldChangeResponse._write_field(instance.field),
  'before': ?instance.before,
  'after': ?instance.after,
  'source': ?FieldChangeResponse._write_source(instance.source),
};
