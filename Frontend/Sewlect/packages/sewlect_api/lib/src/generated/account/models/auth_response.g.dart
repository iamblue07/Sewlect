// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthResponse _$AuthResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'accessToken',
      'refreshToken',
      'tokenType',
      'expiresIn',
    ],
    disallowNullValues: const [
      'accessToken',
      'refreshToken',
      'tokenType',
      'expiresIn',
    ],
  );
  return AuthResponse(
    accessToken: json['accessToken'] as String,
    refreshToken: json['refreshToken'] as String,
    tokenType: json['tokenType'] as String,
    expiresIn: AuthResponse._read_expiresIn(json['expiresIn']),
    additionalProperties:
        AuthResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : AuthResponse._readExtras(
            AuthResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AuthResponseToJson(AuthResponse instance) =>
    <String, dynamic>{
      'accessToken': instance.accessToken,
      'refreshToken': instance.refreshToken,
      'tokenType': instance.tokenType,
      'expiresIn': ?AuthResponse._write_expiresIn(instance.expiresIn),
    };
