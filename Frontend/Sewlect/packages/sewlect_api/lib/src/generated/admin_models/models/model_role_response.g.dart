// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'model_role_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ModelRoleResponse _$ModelRoleResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['role', 'activeModel', 'selectable', 'allowedModels'],
    disallowNullValues: const [
      'role',
      'activeModel',
      'selectable',
      'allowedModels',
    ],
  );
  return ModelRoleResponse(
    role: ModelRoleResponse._read_role(json['role']),
    activeModel: json['activeModel'] as String,
    selectable: json['selectable'] as bool,
    allowedModels: (json['allowedModels'] as List<dynamic>)
        .map((e) => e as String)
        .toList(),
    additionalProperties:
        ModelRoleResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : ModelRoleResponse._readExtras(
            ModelRoleResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ModelRoleResponseToJson(ModelRoleResponse instance) =>
    <String, dynamic>{
      'role': ?ModelRoleResponse._write_role(instance.role),
      'activeModel': instance.activeModel,
      'selectable': instance.selectable,
      'allowedModels': instance.allowedModels,
    };
