// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_parameters.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

JobParameters _$JobParametersFromJson(Map<String, dynamic> json) =>
    JobParameters(
      limit: JobParameters._read_limit(json['limit']),
      model: json['model'] as String?,
      thresholds: (json['thresholds'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as num),
      ),
      minConfidence: json['minConfidence'] as num?,
      reaudit: json['reaudit'] as bool?,
      maxScore: json['maxScore'] as num?,
      dryRun: json['dryRun'] as bool?,
      reprofile: json['reprofile'] as bool?,
      additionalProperties:
          JobParameters._extras(json, 'additionalProperties') == null
          ? const {}
          : JobParameters._readExtras(
              JobParameters._extras(json, 'additionalProperties'),
            ),
    );

Map<String, dynamic> _$JobParametersToJson(JobParameters instance) =>
    <String, dynamic>{
      'limit': ?JobParameters._write_limit(instance.limit),
      'model': ?instance.model,
      'thresholds': ?instance.thresholds,
      'minConfidence': ?instance.minConfidence,
      'reaudit': ?instance.reaudit,
      'maxScore': ?instance.maxScore,
      'dryRun': ?instance.dryRun,
      'reprofile': ?instance.reprofile,
    };
