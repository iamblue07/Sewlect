// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tryon_quota_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TryonQuotaResponse _$TryonQuotaResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['limit', 'remaining', 'freeTryonAvailable'],
    disallowNullValues: const ['limit', 'remaining', 'freeTryonAvailable'],
  );
  return TryonQuotaResponse(
    limit: TryonQuotaResponse._read_limit(json['limit']),
    remaining: TryonQuotaResponse._read_remaining(json['remaining']),
    resetsAt: TryonQuotaResponse._read_resetsAt(json['resetsAt']),
    freeTryonAvailable: json['freeTryonAvailable'] as bool,
    additionalProperties:
        TryonQuotaResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : TryonQuotaResponse._readExtras(
            TryonQuotaResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$TryonQuotaResponseToJson(TryonQuotaResponse instance) =>
    <String, dynamic>{
      'limit': ?TryonQuotaResponse._write_limit(instance.limit),
      'remaining': ?TryonQuotaResponse._write_remaining(instance.remaining),
      'resetsAt': ?TryonQuotaResponse._write_resetsAt(instance.resetsAt),
      'freeTryonAvailable': instance.freeTryonAvailable,
    };
