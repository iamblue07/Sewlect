// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_item_error.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

JobItemError _$JobItemErrorFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['message', 'occurredAt'],
    disallowNullValues: const ['message', 'occurredAt'],
  );
  return JobItemError(
    subjectId: json['subjectId'] as String?,
    message: json['message'] as String,
    occurredAt: JobItemError._read_occurredAt(json['occurredAt']),
    additionalProperties:
        JobItemError._extras(json, 'additionalProperties') == null
        ? const {}
        : JobItemError._readExtras(
            JobItemError._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$JobItemErrorToJson(JobItemError instance) =>
    <String, dynamic>{
      'subjectId': ?instance.subjectId,
      'message': instance.message,
      'occurredAt': ?JobItemError._write_occurredAt(instance.occurredAt),
    };
