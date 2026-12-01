// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tryon_summary_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TryonSummaryResponse _$TryonSummaryResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'status', 'createdAt'],
    disallowNullValues: const ['id', 'status', 'createdAt'],
  );
  return TryonSummaryResponse(
    id: json['id'] as String,
    outfitId: json['outfitId'] as String?,
    status: TryonSummaryResponse._read_status(json['status']),
    resultImageUrl: json['resultImageUrl'] as String?,
    createdAt: TryonSummaryResponse._read_createdAt(json['createdAt']),
    completedAt: TryonSummaryResponse._read_completedAt(json['completedAt']),
    additionalProperties:
        TryonSummaryResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : TryonSummaryResponse._readExtras(
            TryonSummaryResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$TryonSummaryResponseToJson(
  TryonSummaryResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'outfitId': ?instance.outfitId,
  'status': ?TryonSummaryResponse._write_status(instance.status),
  'resultImageUrl': ?instance.resultImageUrl,
  'createdAt': ?TryonSummaryResponse._write_createdAt(instance.createdAt),
  'completedAt': ?TryonSummaryResponse._write_completedAt(instance.completedAt),
};
