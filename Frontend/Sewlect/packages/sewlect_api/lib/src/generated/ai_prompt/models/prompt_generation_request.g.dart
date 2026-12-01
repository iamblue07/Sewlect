// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prompt_generation_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PromptGenerationRequest _$PromptGenerationRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['prompt'],
    disallowNullValues: const ['prompt', 'matchProfile'],
  );
  return PromptGenerationRequest(
    prompt: json['prompt'] as String,
    matchProfile: json['matchProfile'] as bool?,
    additionalProperties:
        PromptGenerationRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : PromptGenerationRequest._readExtras(
            PromptGenerationRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PromptGenerationRequestToJson(
  PromptGenerationRequest instance,
) => <String, dynamic>{
  'prompt': instance.prompt,
  'matchProfile': ?instance.matchProfile,
};
