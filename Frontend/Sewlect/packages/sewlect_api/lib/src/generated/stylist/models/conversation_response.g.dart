// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversation_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConversationResponse _$ConversationResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'conversationId',
      'status',
      'userTurnsRemaining',
      'messages',
      'createdAt',
      'updatedAt',
    ],
    disallowNullValues: const [
      'conversationId',
      'status',
      'userTurnsRemaining',
      'messages',
      'createdAt',
      'updatedAt',
    ],
  );
  return ConversationResponse(
    conversationId: json['conversationId'] as String,
    title: json['title'] as String?,
    status: ConversationResponse._read_status(json['status']),
    userTurnsRemaining: ConversationResponse._read_userTurnsRemaining(
      json['userTurnsRemaining'],
    ),
    messages: (json['messages'] as List<dynamic>)
        .map((e) => MessageResponse.fromJson(e as Map<String, dynamic>))
        .toList(),
    createdAt: ConversationResponse._read_createdAt(json['createdAt']),
    updatedAt: ConversationResponse._read_updatedAt(json['updatedAt']),
    completedAt: ConversationResponse._read_completedAt(json['completedAt']),
    additionalProperties:
        ConversationResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : ConversationResponse._readExtras(
            ConversationResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ConversationResponseToJson(
  ConversationResponse instance,
) => <String, dynamic>{
  'conversationId': instance.conversationId,
  'title': ?instance.title,
  'status': ?ConversationResponse._write_status(instance.status),
  'userTurnsRemaining': ?ConversationResponse._write_userTurnsRemaining(
    instance.userTurnsRemaining,
  ),
  'messages': instance.messages.map((e) => e.toJson()).toList(),
  'createdAt': ?ConversationResponse._write_createdAt(instance.createdAt),
  'updatedAt': ?ConversationResponse._write_updatedAt(instance.updatedAt),
  'completedAt': ?ConversationResponse._write_completedAt(instance.completedAt),
};
