// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'start_job_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StartJobRequest _$StartJobRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['type'],
    disallowNullValues: const [
      'type',
      'limit',
      'model',
      'thresholds',
      'minConfidence',
      'reaudit',
      'maxScore',
      'dryRun',
      'mode',
    ],
  );
  return StartJobRequest(
    type: json['type'] as String,
    limit: StartJobRequest._read_limit(json['limit']),
    model: json['model'] as String?,
    thresholds: (json['thresholds'] as Map<String, dynamic>?)?.map(
      (k, e) => MapEntry(k, e as num),
    ),
    minConfidence: json['minConfidence'] as num?,
    reaudit: json['reaudit'] as bool?,
    maxScore: json['maxScore'] as num?,
    dryRun: json['dryRun'] as bool?,
    mode: StartJobRequest._read_mode(json['mode']),
    additionalProperties:
        StartJobRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : StartJobRequest._readExtras(
            StartJobRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$StartJobRequestToJson(StartJobRequest instance) =>
    <String, dynamic>{
      'type': instance.type,
      'limit': ?StartJobRequest._write_limit(instance.limit),
      'model': ?instance.model,
      'thresholds': ?instance.thresholds,
      'minConfidence': ?instance.minConfidence,
      'reaudit': ?instance.reaudit,
      'maxScore': ?instance.maxScore,
      'dryRun': ?instance.dryRun,
      'mode': ?StartJobRequest._write_mode(instance.mode),
    };
