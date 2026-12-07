// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bulk_apply_preview_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BulkApplyPreviewResponse _$BulkApplyPreviewResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['minConfidence', 'audits', 'changes'],
    disallowNullValues: const ['minConfidence', 'audits', 'changes'],
  );
  return BulkApplyPreviewResponse(
    minConfidence: json['minConfidence'] as num,
    audits: BulkApplyPreviewResponse._read_audits(json['audits']),
    changes: BulkApplyPreviewResponse._read_changes(json['changes']),
    additionalProperties:
        BulkApplyPreviewResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : BulkApplyPreviewResponse._readExtras(
            BulkApplyPreviewResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$BulkApplyPreviewResponseToJson(
  BulkApplyPreviewResponse instance,
) => <String, dynamic>{
  'minConfidence': instance.minConfidence,
  'audits': ?BulkApplyPreviewResponse._write_audits(instance.audits),
  'changes': ?BulkApplyPreviewResponse._write_changes(instance.changes),
};
