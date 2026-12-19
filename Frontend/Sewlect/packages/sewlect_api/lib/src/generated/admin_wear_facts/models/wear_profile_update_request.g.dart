// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wear_profile_update_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WearProfileUpdateRequest _$WearProfileUpdateRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['facts'],
    disallowNullValues: const ['facts'],
  );
  return WearProfileUpdateRequest(
    facts: Map<String, String>.from(json['facts'] as Map),
    additionalProperties:
        WearProfileUpdateRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : WearProfileUpdateRequest._readExtras(
            WearProfileUpdateRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$WearProfileUpdateRequestToJson(
  WearProfileUpdateRequest instance,
) => <String, dynamic>{'facts': instance.facts};
