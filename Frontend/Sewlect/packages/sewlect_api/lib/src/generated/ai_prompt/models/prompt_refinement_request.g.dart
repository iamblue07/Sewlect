// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prompt_refinement_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PromptRefinementRequest _$PromptRefinementRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['prompt'],
    disallowNullValues: const ['prompt'],
  );
  return PromptRefinementRequest(
    prompt: json['prompt'] as String,
    additionalProperties:
        PromptRefinementRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : PromptRefinementRequest._readExtras(
            PromptRefinementRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PromptRefinementRequestToJson(
  PromptRefinementRequest instance,
) => <String, dynamic>{'prompt': instance.prompt};
