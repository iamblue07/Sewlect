// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AccountResponse _$AccountResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'email', 'role', 'createdAt', 'onboarding'],
    disallowNullValues: const [
      'id',
      'email',
      'role',
      'createdAt',
      'onboarding',
    ],
  );
  return AccountResponse(
    id: json['id'] as String,
    email: json['email'] as String,
    role: AccountResponse._read_role(json['role']),
    displayName: json['displayName'] as String?,
    createdAt: AccountResponse._read_createdAt(json['createdAt']),
    onboarding: OnboardingState.fromJson(
      json['onboarding'] as Map<String, dynamic>,
    ),
    avatar: json['avatar'] == null
        ? null
        : AvatarResponse.fromJson(json['avatar'] as Map<String, dynamic>),
    additionalProperties:
        AccountResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : AccountResponse._readExtras(
            AccountResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AccountResponseToJson(AccountResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'email': instance.email,
      'role': ?AccountResponse._write_role(instance.role),
      'displayName': ?instance.displayName,
      'createdAt': ?AccountResponse._write_createdAt(instance.createdAt),
      'onboarding': instance.onboarding.toJson(),
      'avatar': ?instance.avatar?.toJson(),
    };
