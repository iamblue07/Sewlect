// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_job_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminJobResponse _$AdminJobResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'type',
      'conflictGroup',
      'status',
      'parameters',
      'total',
      'processed',
      'failed',
      'attempt',
      'cancelRequested',
      'recentErrors',
      'summary',
      'createdAt',
    ],
    disallowNullValues: const [
      'id',
      'type',
      'conflictGroup',
      'status',
      'parameters',
      'total',
      'processed',
      'failed',
      'attempt',
      'cancelRequested',
      'recentErrors',
      'summary',
      'createdAt',
    ],
  );
  return AdminJobResponse(
    id: json['id'] as String,
    type: json['type'] as String,
    conflictGroup: json['conflictGroup'] as String,
    status: AdminJobResponse._read_status(json['status']),
    parameters: JobParameters.fromJson(
      json['parameters'] as Map<String, dynamic>,
    ),
    total: AdminJobResponse._read_total(json['total']),
    processed: AdminJobResponse._read_processed(json['processed']),
    failed: AdminJobResponse._read_failed(json['failed']),
    attempt: AdminJobResponse._read_attempt(json['attempt']),
    startedBy: json['startedBy'] as String?,
    cancelRequested: json['cancelRequested'] as bool,
    recentErrors: (json['recentErrors'] as List<dynamic>)
        .map((e) => JobItemError.fromJson(e as Map<String, dynamic>))
        .toList(),
    summary: AdminJobResponse._read_summary(json['summary']),
    errorMessage: json['errorMessage'] as String?,
    createdAt: AdminJobResponse._read_createdAt(json['createdAt']),
    startedAt: AdminJobResponse._read_startedAt(json['startedAt']),
    lastProgressAt: AdminJobResponse._read_lastProgressAt(
      json['lastProgressAt'],
    ),
    finishedAt: AdminJobResponse._read_finishedAt(json['finishedAt']),
    itemsPerMinute: json['itemsPerMinute'] as num?,
    estimatedFinishAt: AdminJobResponse._read_estimatedFinishAt(
      json['estimatedFinishAt'],
    ),
    additionalProperties:
        AdminJobResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : AdminJobResponse._readExtras(
            AdminJobResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AdminJobResponseToJson(AdminJobResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'conflictGroup': instance.conflictGroup,
      'status': ?AdminJobResponse._write_status(instance.status),
      'parameters': instance.parameters.toJson(),
      'total': ?AdminJobResponse._write_total(instance.total),
      'processed': ?AdminJobResponse._write_processed(instance.processed),
      'failed': ?AdminJobResponse._write_failed(instance.failed),
      'attempt': ?AdminJobResponse._write_attempt(instance.attempt),
      'startedBy': ?instance.startedBy,
      'cancelRequested': instance.cancelRequested,
      'recentErrors': instance.recentErrors.map((e) => e.toJson()).toList(),
      'summary': ?AdminJobResponse._write_summary(instance.summary),
      'errorMessage': ?instance.errorMessage,
      'createdAt': ?AdminJobResponse._write_createdAt(instance.createdAt),
      'startedAt': ?AdminJobResponse._write_startedAt(instance.startedAt),
      'lastProgressAt': ?AdminJobResponse._write_lastProgressAt(
        instance.lastProgressAt,
      ),
      'finishedAt': ?AdminJobResponse._write_finishedAt(instance.finishedAt),
      'itemsPerMinute': ?instance.itemsPerMinute,
      'estimatedFinishAt': ?AdminJobResponse._write_estimatedFinishAt(
        instance.estimatedFinishAt,
      ),
    };
