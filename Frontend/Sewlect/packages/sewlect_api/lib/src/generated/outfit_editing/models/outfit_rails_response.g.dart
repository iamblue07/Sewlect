// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'outfit_rails_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OutfitRailsResponse _$OutfitRailsResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['outfitId', 'rails'],
    disallowNullValues: const ['outfitId', 'rails'],
  );
  return OutfitRailsResponse(
    outfitId: json['outfitId'] as String,
    rails: (json['rails'] as List<dynamic>)
        .map((e) => RailResponse.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        OutfitRailsResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : OutfitRailsResponse._readExtras(
            OutfitRailsResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$OutfitRailsResponseToJson(
  OutfitRailsResponse instance,
) => <String, dynamic>{
  'outfitId': instance.outfitId,
  'rails': instance.rails.map((e) => e.toJson()).toList(),
};
