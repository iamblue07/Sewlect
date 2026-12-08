// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bulk_retire_preview_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BulkRetirePreviewResponse _$BulkRetirePreviewResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['maxScore', 'audits'],
    disallowNullValues: const ['maxScore', 'audits'],
  );
  return BulkRetirePreviewResponse(
    maxScore: json['maxScore'] as num,
    audits: BulkRetirePreviewResponse._read_audits(json['audits']),
    additionalProperties:
        BulkRetirePreviewResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : BulkRetirePreviewResponse._readExtras(
            BulkRetirePreviewResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$BulkRetirePreviewResponseToJson(
  BulkRetirePreviewResponse instance,
) => <String, dynamic>{
  'maxScore': instance.maxScore,
  'audits': ?BulkRetirePreviewResponse._write_audits(instance.audits),
};
