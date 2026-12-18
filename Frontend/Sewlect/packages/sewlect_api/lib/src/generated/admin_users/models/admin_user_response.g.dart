// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_user_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminUserResponse _$AdminUserResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'email',
      'role',
      'createdAt',
      'completedTryons',
      'freeTryonUsed',
    ],
    disallowNullValues: const [
      'id',
      'email',
      'role',
      'createdAt',
      'completedTryons',
      'freeTryonUsed',
    ],
  );
  return AdminUserResponse(
    id: json['id'] as String,
    email: json['email'] as String,
    displayName: json['displayName'] as String?,
    role: AdminUserResponse._read_role(json['role']),
    createdAt: AdminUserResponse._read_createdAt(json['createdAt']),
    completedTryons: AdminUserResponse._read_completedTryons(
      json['completedTryons'],
    ),
    freeTryonUsed: json['freeTryonUsed'] as bool,
    additionalProperties:
        AdminUserResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : AdminUserResponse._readExtras(
            AdminUserResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AdminUserResponseToJson(AdminUserResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'email': instance.email,
      'displayName': ?instance.displayName,
      'role': ?AdminUserResponse._write_role(instance.role),
      'createdAt': ?AdminUserResponse._write_createdAt(instance.createdAt),
      'completedTryons': ?AdminUserResponse._write_completedTryons(
        instance.completedTryons,
      ),
      'freeTryonUsed': instance.freeTryonUsed,
    };
