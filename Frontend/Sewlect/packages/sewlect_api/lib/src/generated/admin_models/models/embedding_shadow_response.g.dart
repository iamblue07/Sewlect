// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'embedding_shadow_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EmbeddingShadowResponse _$EmbeddingShadowResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'previousActive',
      'filled',
      'total',
      'indexReady',
      'complete',
    ],
    disallowNullValues: const [
      'previousActive',
      'filled',
      'total',
      'indexReady',
      'complete',
    ],
  );
  return EmbeddingShadowResponse(
    model: json['model'] as String?,
    previousActive: json['previousActive'] as bool,
    filled: EmbeddingShadowResponse._read_filled(json['filled']),
    total: EmbeddingShadowResponse._read_total(json['total']),
    indexReady: json['indexReady'] as bool,
    complete: json['complete'] as bool,
    additionalProperties:
        EmbeddingShadowResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : EmbeddingShadowResponse._readExtras(
            EmbeddingShadowResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$EmbeddingShadowResponseToJson(
  EmbeddingShadowResponse instance,
) => <String, dynamic>{
  'model': ?instance.model,
  'previousActive': instance.previousActive,
  'filled': ?EmbeddingShadowResponse._write_filled(instance.filled),
  'total': ?EmbeddingShadowResponse._write_total(instance.total),
  'indexReady': instance.indexReady,
  'complete': instance.complete,
};
