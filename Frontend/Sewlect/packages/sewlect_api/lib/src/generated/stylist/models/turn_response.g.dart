// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'turn_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TurnResponse _$TurnResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'conversationId',
      'status',
      'userTurnsRemaining',
      'assistantMessage',
    ],
    disallowNullValues: const [
      'conversationId',
      'status',
      'userTurnsRemaining',
      'assistantMessage',
    ],
  );
  return TurnResponse(
    conversationId: json['conversationId'] as String,
    status: TurnResponse._read_status(json['status']),
    userTurnsRemaining: TurnResponse._read_userTurnsRemaining(
      json['userTurnsRemaining'],
    ),
    userMessage: json['userMessage'] == null
        ? null
        : MessageResponse.fromJson(json['userMessage'] as Map<String, dynamic>),
    assistantMessage: MessageResponse.fromJson(
      json['assistantMessage'] as Map<String, dynamic>,
    ),
    additionalProperties:
        TurnResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : TurnResponse._readExtras(
            TurnResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$TurnResponseToJson(TurnResponse instance) =>
    <String, dynamic>{
      'conversationId': instance.conversationId,
      'status': ?TurnResponse._write_status(instance.status),
      'userTurnsRemaining': ?TurnResponse._write_userTurnsRemaining(
        instance.userTurnsRemaining,
      ),
      'userMessage': ?instance.userMessage?.toJson(),
      'assistantMessage': instance.assistantMessage.toJson(),
    };
