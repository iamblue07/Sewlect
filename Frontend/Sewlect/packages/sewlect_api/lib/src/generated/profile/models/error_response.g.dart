// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'error_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ErrorResponse _$ErrorResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['timestamp', 'status', 'error', 'message', 'path'],
    disallowNullValues: const [
      'timestamp',
      'status',
      'error',
      'message',
      'path',
    ],
  );
  return ErrorResponse(
    timestamp: ErrorResponse._read_timestamp(json['timestamp']),
    status: ErrorResponse._read_status(json['status']),
    error: json['error'] as String,
    message: json['message'] as String,
    path: json['path'] as String,
    correlationId: json['correlationId'] as String?,
    fieldErrors: (json['fieldErrors'] as Map<String, dynamic>?)?.map(
      (k, e) => MapEntry(k, e as String),
    ),
    code: json['code'] as String?,
    additionalProperties:
        ErrorResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : ErrorResponse._readExtras(
            ErrorResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ErrorResponseToJson(ErrorResponse instance) =>
    <String, dynamic>{
      'timestamp': ?ErrorResponse._write_timestamp(instance.timestamp),
      'status': ?ErrorResponse._write_status(instance.status),
      'error': instance.error,
      'message': instance.message,
      'path': instance.path,
      'correlationId': ?instance.correlationId,
      'fieldErrors': ?instance.fieldErrors,
      'code': ?instance.code,
    };
