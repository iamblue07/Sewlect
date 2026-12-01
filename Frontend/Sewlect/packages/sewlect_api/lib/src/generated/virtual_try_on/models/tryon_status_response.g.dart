// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tryon_status_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TryonStatusResponse _$TryonStatusResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'status', 'totalSteps', 'completedSteps'],
    disallowNullValues: const ['id', 'status', 'totalSteps', 'completedSteps'],
  );
  return TryonStatusResponse(
    id: json['id'] as String,
    status: TryonStatusResponse._read_status(json['status']),
    resultImageUrl: json['resultImageUrl'] as String?,
    errorMessage: json['errorMessage'] as String?,
    totalSteps: TryonStatusResponse._read_totalSteps(json['totalSteps']),
    completedSteps: TryonStatusResponse._read_completedSteps(
      json['completedSteps'],
    ),
    currentProductId: json['currentProductId'] as String?,
    additionalProperties:
        TryonStatusResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : TryonStatusResponse._readExtras(
            TryonStatusResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$TryonStatusResponseToJson(
  TryonStatusResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'status': ?TryonStatusResponse._write_status(instance.status),
  'resultImageUrl': ?instance.resultImageUrl,
  'errorMessage': ?instance.errorMessage,
  'totalSteps': ?TryonStatusResponse._write_totalSteps(instance.totalSteps),
  'completedSteps': ?TryonStatusResponse._write_completedSteps(
    instance.completedSteps,
  ),
  'currentProductId': ?instance.currentProductId,
};
