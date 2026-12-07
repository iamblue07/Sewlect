// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'apply_audit_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApplyAuditRequest _$ApplyAuditRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['changes'],
    disallowNullValues: const ['changes'],
  );
  return ApplyAuditRequest(
    changes: Map<String, String>.from(json['changes'] as Map),
    additionalProperties:
        ApplyAuditRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : ApplyAuditRequest._readExtras(
            ApplyAuditRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ApplyAuditRequestToJson(ApplyAuditRequest instance) =>
    <String, dynamic>{'changes': instance.changes};
