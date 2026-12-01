// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'style_tag_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StyleTagResponse _$StyleTagResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'name'],
    disallowNullValues: const ['id', 'name'],
  );
  return StyleTagResponse(
    id: json['id'] as String,
    name: json['name'] as String,
    additionalProperties:
        StyleTagResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : StyleTagResponse._readExtras(
            StyleTagResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$StyleTagResponseToJson(StyleTagResponse instance) =>
    <String, dynamic>{'id': instance.id, 'name': instance.name};
