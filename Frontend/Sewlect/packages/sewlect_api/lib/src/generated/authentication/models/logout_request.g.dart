// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'logout_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LogoutRequest _$LogoutRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['refreshToken'],
    disallowNullValues: const ['refreshToken'],
  );
  return LogoutRequest(
    refreshToken: json['refreshToken'] as String,
    additionalProperties:
        LogoutRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : LogoutRequest._readExtras(
            LogoutRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$LogoutRequestToJson(LogoutRequest instance) =>
    <String, dynamic>{'refreshToken': instance.refreshToken};
