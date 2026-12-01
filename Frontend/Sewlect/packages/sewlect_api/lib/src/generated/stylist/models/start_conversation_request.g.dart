// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'start_conversation_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StartConversationRequest _$StartConversationRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['message'],
    disallowNullValues: const ['message'],
  );
  return StartConversationRequest(
    message: json['message'] as String,
    additionalProperties:
        StartConversationRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : StartConversationRequest._readExtras(
            StartConversationRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$StartConversationRequestToJson(
  StartConversationRequest instance,
) => <String, dynamic>{'message': instance.message};
