// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'health_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HealthResponse _$HealthResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['redisUp'],
    disallowNullValues: const ['redisUp'],
  );
  return HealthResponse(
    redisUp: json['redisUp'] as bool,
    databaseSizeBytes: HealthResponse._read_databaseSizeBytes(
      json['databaseSizeBytes'],
    ),
    additionalProperties:
        HealthResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : HealthResponse._readExtras(
            HealthResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$HealthResponseToJson(HealthResponse instance) =>
    <String, dynamic>{
      'redisUp': instance.redisUp,
      'databaseSizeBytes': ?HealthResponse._write_databaseSizeBytes(
        instance.databaseSizeBytes,
      ),
    };
