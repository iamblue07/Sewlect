// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_style_preferences_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateStylePreferencesRequest _$UpdateStylePreferencesRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['styleTagIds'],
    disallowNullValues: const ['styleTagIds'],
  );
  return UpdateStylePreferencesRequest(
    styleTagIds: (json['styleTagIds'] as List<dynamic>)
        .map((e) => e as String)
        .toList(),
    additionalProperties:
        UpdateStylePreferencesRequest._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : UpdateStylePreferencesRequest._readExtras(
            UpdateStylePreferencesRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$UpdateStylePreferencesRequestToJson(
  UpdateStylePreferencesRequest instance,
) => <String, dynamic>{'styleTagIds': instance.styleTagIds};
