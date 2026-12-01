// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'interaction_state_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InteractionStateResponse _$InteractionStateResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['active', 'engagement'],
    disallowNullValues: const ['active', 'engagement'],
  );
  return InteractionStateResponse(
    active: json['active'] as bool,
    engagement: OutfitEngagement.fromJson(
      json['engagement'] as Map<String, dynamic>,
    ),
    additionalProperties:
        InteractionStateResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : InteractionStateResponse._readExtras(
            InteractionStateResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$InteractionStateResponseToJson(
  InteractionStateResponse instance,
) => <String, dynamic>{
  'active': instance.active,
  'engagement': instance.engagement.toJson(),
};
