// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rail_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RailResponse _$RailResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['role', 'removable', 'alternatives'],
    disallowNullValues: const ['role', 'removable', 'alternatives'],
  );
  return RailResponse(
    role: RailResponse._read_role(json['role']),
    itemId: json['itemId'] as String?,
    current: json['current'] == null
        ? null
        : OutfitItemView.fromJson(json['current'] as Map<String, dynamic>),
    removable: json['removable'] as bool,
    alternatives: (json['alternatives'] as List<dynamic>)
        .map(
          (e) =>
              AlternativeCandidateResponse.fromJson(e as Map<String, dynamic>),
        )
        .toList(),
    additionalProperties:
        RailResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : RailResponse._readExtras(
            RailResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RailResponseToJson(RailResponse instance) =>
    <String, dynamic>{
      'role': ?RailResponse._write_role(instance.role),
      'itemId': ?instance.itemId,
      'current': ?instance.current?.toJson(),
      'removable': instance.removable,
      'alternatives': instance.alternatives.map((e) => e.toJson()).toList(),
    };
