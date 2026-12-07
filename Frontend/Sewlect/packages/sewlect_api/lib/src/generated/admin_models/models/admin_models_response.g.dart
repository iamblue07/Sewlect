// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_models_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminModelsResponse _$AdminModelsResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['roles', 'guardModel', 'shadow'],
    disallowNullValues: const ['roles', 'guardModel', 'shadow'],
  );
  return AdminModelsResponse(
    roles: (json['roles'] as List<dynamic>)
        .map((e) => ModelRoleResponse.fromJson(e as Map<String, dynamic>))
        .toList(),
    guardModel: json['guardModel'] as String,
    shadow: EmbeddingShadowResponse.fromJson(
      json['shadow'] as Map<String, dynamic>,
    ),
    additionalProperties:
        AdminModelsResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : AdminModelsResponse._readExtras(
            AdminModelsResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AdminModelsResponseToJson(
  AdminModelsResponse instance,
) => <String, dynamic>{
  'roles': instance.roles.map((e) => e.toJson()).toList(),
  'guardModel': instance.guardModel,
  'shadow': instance.shadow.toJson(),
};
