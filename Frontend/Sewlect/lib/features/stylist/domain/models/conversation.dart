import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/stylist/domain/enums/conversation_status.dart';
import 'package:sewlect/features/stylist/domain/enums/message_role.dart';
import 'package:sewlect/features/stylist/domain/enums/plan_standing.dart';
import 'package:sewlect/features/stylist/domain/models/proposal.dart';
import 'package:sewlect/features/stylist/domain/models/stylist_message.dart';
import 'package:sewlect/features/stylist/domain/models/turn.dart';

part 'conversation.freezed.dart';

@freezed
abstract class Conversation with _$Conversation {
  const factory({
    required String id,
    required ConversationStatus status,
    required int turnsLeft,
    required List<StylistMessage> messages,
    required DateTime createdAt,
    required DateTime updatedAt,
    String? title,
    DateTime? completedAt,
  }) = _Conversation;

  factory startedBy(Turn turn) => Conversation(
    id: turn.conversationId,
    status: turn.status,
    turnsLeft: turn.turnsLeft,
    title: turn.reply.proposal?.title,
    messages: [?turn.userMessage, turn.reply],
    createdAt: turn.userMessage?.createdAt ?? turn.reply.createdAt,
    updatedAt: turn.reply.createdAt,
  );

  const new _();

  Conversation afterTurn(Turn turn) => copyWith(
    status: turn.status,
    turnsLeft: turn.turnsLeft,
    title: turn.reply.proposal?.title ?? title,
    messages: [...messages, ?turn.userMessage, turn.reply],
    updatedAt: turn.reply.createdAt,
  );

  bool get isOpen => status == ConversationStatus.open;

  Proposal? get latestProposal => _latestProposalMessage?.proposal;

  bool get canAskForPlan {
    if (!isOpen || !messages.any((m) => m.role == MessageRole.user)) {
      return false;
    }
    final reply = messages
        .where((message) => message.role == MessageRole.assistant)
        .lastOrNull;
    return reply?.proposal == null || reply != messages.last;
  }

  PlanStanding standingOf(StylistMessage plan) {
    if (plan.id != _latestProposalMessage?.id) {
      return PlanStanding.replaced;
    }
    if (plan.id != messages.last.id) {
      return PlanStanding.outdated;
    }
    return isOpen ? PlanStanding.current : PlanStanding.confirmed;
  }

  StylistMessage? get _latestProposalMessage =>
      messages.where((message) => message.proposal != null).lastOrNull;
}
