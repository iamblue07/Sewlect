// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tryon_submit_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TryonSubmitRequest _$TryonSubmitRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['outfitId'],
    disallowNullValues: const ['outfitId', 'fresh'],
  );
  return TryonSubmitRequest(
    outfitId: json['outfitId'] as String,
    fresh: json['fresh'] as bool?,
    additionalProperties:
        TryonSubmitRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : TryonSubmitRequest._readExtras(
            TryonSubmitRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$TryonSubmitRequestToJson(TryonSubmitRequest instance) =>
    <String, dynamic>{'outfitId': instance.outfitId, 'fresh': ?instance.fresh};
