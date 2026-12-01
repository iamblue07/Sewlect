// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'send_message_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SendMessageRequest _$SendMessageRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['content'],
    disallowNullValues: const ['content'],
  );
  return SendMessageRequest(
    content: json['content'] as String,
    additionalProperties:
        SendMessageRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : SendMessageRequest._readExtras(
            SendMessageRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$SendMessageRequestToJson(SendMessageRequest instance) =>
    <String, dynamic>{'content': instance.content};
