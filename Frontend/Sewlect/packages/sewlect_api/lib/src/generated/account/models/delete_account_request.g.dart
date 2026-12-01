// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delete_account_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeleteAccountRequest _$DeleteAccountRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['password'],
    disallowNullValues: const ['password'],
  );
  return DeleteAccountRequest(
    password: json['password'] as String,
    additionalProperties:
        DeleteAccountRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : DeleteAccountRequest._readExtras(
            DeleteAccountRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$DeleteAccountRequestToJson(
  DeleteAccountRequest instance,
) => <String, dynamic>{'password': instance.password};
