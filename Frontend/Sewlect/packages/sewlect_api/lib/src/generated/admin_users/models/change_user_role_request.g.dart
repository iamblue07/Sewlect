// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'change_user_role_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChangeUserRoleRequest _$ChangeUserRoleRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['role'],
    disallowNullValues: const ['role'],
  );
  return ChangeUserRoleRequest(
    role: ChangeUserRoleRequest._read_role(json['role']),
    additionalProperties:
        ChangeUserRoleRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : ChangeUserRoleRequest._readExtras(
            ChangeUserRoleRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ChangeUserRoleRequestToJson(
  ChangeUserRoleRequest instance,
) => <String, dynamic>{
  'role': ?ChangeUserRoleRequest._write_role(instance.role),
};
