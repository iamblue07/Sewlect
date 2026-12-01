// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tryon_submit_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TryonSubmitRequest _$TryonSubmitRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['outfitId'],
    disallowNullValues: const ['outfitId'],
  );
  return TryonSubmitRequest(
    outfitId: json['outfitId'] as String,
    additionalProperties:
        TryonSubmitRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : TryonSubmitRequest._readExtras(
            TryonSubmitRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$TryonSubmitRequestToJson(TryonSubmitRequest instance) =>
    <String, dynamic>{'outfitId': instance.outfitId};
