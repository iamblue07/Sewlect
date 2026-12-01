// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversation_summary_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConversationSummaryResponse _$ConversationSummaryResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['conversationId', 'status', 'createdAt', 'updatedAt'],
    disallowNullValues: const [
      'conversationId',
      'status',
      'createdAt',
      'updatedAt',
    ],
  );
  return ConversationSummaryResponse(
    conversationId: json['conversationId'] as String,
    title: json['title'] as String?,
    status: ConversationSummaryResponse._read_status(json['status']),
    createdAt: ConversationSummaryResponse._read_createdAt(json['createdAt']),
    updatedAt: ConversationSummaryResponse._read_updatedAt(json['updatedAt']),
    additionalProperties:
        ConversationSummaryResponse._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : ConversationSummaryResponse._readExtras(
            ConversationSummaryResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ConversationSummaryResponseToJson(
  ConversationSummaryResponse instance,
) => <String, dynamic>{
  'conversationId': instance.conversationId,
  'title': ?instance.title,
  'status': ?ConversationSummaryResponse._write_status(instance.status),
  'createdAt': ?ConversationSummaryResponse._write_createdAt(
    instance.createdAt,
  ),
  'updatedAt': ?ConversationSummaryResponse._write_updatedAt(
    instance.updatedAt,
  ),
};
