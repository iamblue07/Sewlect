// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prompt_search_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PromptSearchResponse _$PromptSearchResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['outfits', 'fallback'],
    disallowNullValues: const ['outfits', 'fallback'],
  );
  return PromptSearchResponse(
    outfits: (json['outfits'] as List<dynamic>)
        .map((e) => OutfitResponse.fromJson(e as Map<String, dynamic>))
        .toList(),
    fallback: json['fallback'] as bool,
    additionalProperties:
        PromptSearchResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : PromptSearchResponse._readExtras(
            PromptSearchResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PromptSearchResponseToJson(
  PromptSearchResponse instance,
) => <String, dynamic>{
  'outfits': instance.outfits.map((e) => e.toJson()).toList(),
  'fallback': instance.fallback,
};
