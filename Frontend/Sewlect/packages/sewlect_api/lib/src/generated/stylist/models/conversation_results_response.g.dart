// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversation_results_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConversationResultsResponse _$ConversationResultsResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['conversationId', 'status', 'searches'],
    disallowNullValues: const ['conversationId', 'status', 'searches'],
  );
  return ConversationResultsResponse(
    conversationId: json['conversationId'] as String,
    status: ConversationResultsResponse._read_status(json['status']),
    searches: (json['searches'] as List<dynamic>)
        .map((e) => SearchResultResponse.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        ConversationResultsResponse._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : ConversationResultsResponse._readExtras(
            ConversationResultsResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ConversationResultsResponseToJson(
  ConversationResultsResponse instance,
) => <String, dynamic>{
  'conversationId': instance.conversationId,
  'status': ?ConversationResultsResponse._write_status(instance.status),
  'searches': instance.searches.map((e) => e.toJson()).toList(),
};
