// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MessageResponse _$MessageResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'messageId',
      'sequence',
      'role',
      'content',
      'createdAt',
    ],
    disallowNullValues: const [
      'messageId',
      'sequence',
      'role',
      'content',
      'createdAt',
    ],
  );
  return MessageResponse(
    messageId: json['messageId'] as String,
    sequence: MessageResponse._read_sequence(json['sequence']),
    role: MessageResponse._read_role(json['role']),
    content: json['content'] as String,
    proposal: json['proposal'] == null
        ? null
        : ProposalResponse.fromJson(json['proposal'] as Map<String, dynamic>),
    createdAt: MessageResponse._read_createdAt(json['createdAt']),
    additionalProperties:
        MessageResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : MessageResponse._readExtras(
            MessageResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$MessageResponseToJson(MessageResponse instance) =>
    <String, dynamic>{
      'messageId': instance.messageId,
      'sequence': ?MessageResponse._write_sequence(instance.sequence),
      'role': ?MessageResponse._write_role(instance.role),
      'content': instance.content,
      'proposal': ?instance.proposal?.toJson(),
      'createdAt': ?MessageResponse._write_createdAt(instance.createdAt),
    };
