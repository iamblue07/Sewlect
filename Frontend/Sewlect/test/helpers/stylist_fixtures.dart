import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect/features/stylist/domain/enums/conversation_status.dart';
import 'package:sewlect/features/stylist/domain/enums/message_role.dart';
import 'package:sewlect/features/stylist/domain/enums/search_status.dart';
import 'package:sewlect/features/stylist/domain/models/conversation.dart';
import 'package:sewlect/features/stylist/domain/models/conversation_summary.dart';
import 'package:sewlect/features/stylist/domain/models/proposal.dart';
import 'package:sewlect/features/stylist/domain/models/stylist_message.dart';
import 'package:sewlect/features/stylist/domain/models/stylist_results.dart';
import 'package:sewlect/features/stylist/domain/models/stylist_search.dart';
import 'package:sewlect/features/stylist/domain/models/turn.dart';

final testChatTime = DateTime.utc(2026, 12, 3, 10);

const testProposal = Proposal(
  title: 'Garden wedding in June',
  summary:
      'A light, relaxed look for an outdoor wedding, around €200, in soft '
      'blues and neutrals, with shoes that are easy to stand in on grass and '
      'a layer for the cooler evening.',
);

StylistMessage userMessage(String content, {int sequence = 0, String? id}) =>
    StylistMessage(
      id: id ?? 'm$sequence',
      sequence: sequence,
      role: MessageRole.user,
      content: content,
      createdAt: testChatTime.add(Duration(minutes: sequence)),
    );

StylistMessage stylistReply(
  String content, {
  int sequence = 1,
  String? id,
  Proposal? proposal,
}) => StylistMessage(
  id: id ?? 'm$sequence',
  sequence: sequence,
  role: MessageRole.assistant,
  content: content,
  createdAt: testChatTime.add(Duration(minutes: sequence)),
  proposal: proposal,
);

List<StylistMessage> questionMessages() => [
  userMessage('My sister gets married in June. What do I wear?'),
  stylistReply('Lovely. Is it indoors or outdoors, and how formal?'),
];

List<StylistMessage> planMessages() => [
  ...questionMessages(),
  userMessage('Outdoors, nothing too formal. Around €200.', sequence: 2),
  stylistReply(
    "Here's what I'd search for.",
    sequence: 3,
    proposal: testProposal,
  ),
];

Conversation testConversation({
  String id = 'c1',
  ConversationStatus status = ConversationStatus.open,
  int turnsLeft = 12,
  List<StylistMessage>? messages,
  String? title,
}) => Conversation(
  id: id,
  status: status,
  turnsLeft: turnsLeft,
  title: title,
  messages: messages ?? questionMessages(),
  createdAt: testChatTime,
  updatedAt: testChatTime,
);

Turn testTurn({
  String conversationId = 'c1',
  ConversationStatus status = ConversationStatus.open,
  int turnsLeft = 12,
  String? sent,
  String reply = 'How formal should it be?',
  Proposal? proposal,
  int sequence = 10,
}) => Turn(
  conversationId: conversationId,
  status: status,
  turnsLeft: turnsLeft,
  userMessage: sent == null ? null : userMessage(sent, sequence: sequence),
  reply: stylistReply(reply, sequence: sequence + 1, proposal: proposal),
);

ConversationSummary testSummary({
  String id = 'c1',
  ConversationStatus status = ConversationStatus.open,
  String? title,
  DateTime? updatedAt,
}) => ConversationSummary(
  id: id,
  status: status,
  title: title,
  createdAt: testChatTime,
  updatedAt: updatedAt ?? testChatTime,
);

StylistSearch testSearch({
  List<Outfit> outfits = const [],
  bool forSomeoneElse = false,
  int position = 0,
  SearchStatus status = SearchStatus.succeeded,
}) => StylistSearch(
  id: 'search-$position',
  position: position,
  title: 'Garden wedding in June',
  forSomeoneElse: forSomeoneElse,
  status: status,
  outfits: outfits,
);

StylistResults testResults({
  ConversationStatus status = ConversationStatus.complete,
  List<Outfit> outfits = const [],
  bool forSomeoneElse = false,
}) => StylistResults(
  status: status,
  searches: [testSearch(outfits: outfits, forSomeoneElse: forSomeoneElse)],
);
