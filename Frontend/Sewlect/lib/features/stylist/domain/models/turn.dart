import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/stylist/domain/enums/conversation_status.dart';
import 'package:sewlect/features/stylist/domain/models/stylist_message.dart';

part 'turn.freezed.dart';

@freezed
abstract class Turn with _$Turn {
  const factory({
    required String conversationId,
    required ConversationStatus status,
    required int turnsLeft,
    required StylistMessage reply,
    StylistMessage? userMessage,
  }) = _Turn;
}
