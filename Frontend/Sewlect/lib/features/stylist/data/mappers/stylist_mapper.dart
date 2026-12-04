import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect/features/stylist/domain/enums/conversation_status.dart';
import 'package:sewlect/features/stylist/domain/enums/message_role.dart';
import 'package:sewlect/features/stylist/domain/enums/search_status.dart';
import 'package:sewlect/features/stylist/domain/models/conversation.dart';
import 'package:sewlect/features/stylist/domain/models/conversation_page.dart';
import 'package:sewlect/features/stylist/domain/models/conversation_summary.dart';
import 'package:sewlect/features/stylist/domain/models/proposal.dart';
import 'package:sewlect/features/stylist/domain/models/stylist_message.dart';
import 'package:sewlect/features/stylist/domain/models/stylist_results.dart';
import 'package:sewlect/features/stylist/domain/models/stylist_search.dart';
import 'package:sewlect/features/stylist/domain/models/turn.dart';
import 'package:sewlect_api/sewlect_api.dart' as api;

ConversationStatus _statusFromWire(String wire) => switch (wire) {
  'OPEN' => ConversationStatus.open,
  'EXECUTING' => ConversationStatus.executing,
  'COMPLETE' => ConversationStatus.complete,
  _ => ConversationStatus.failed,
};

extension MessageResponseMapper on api.MessageResponse {
  StylistMessage toDomain() => StylistMessage(
    id: messageId,
    sequence: sequence,
    role: role.toJson() == 'USER' ? MessageRole.user : MessageRole.assistant,
    content: content,
    createdAt: createdAt,
    proposal: switch (proposal) {
      final proposal? => Proposal(
        title: proposal.title,
        summary: proposal.summary,
      ),
      null => null,
    },
  );
}

extension TurnResponseMapper on api.TurnResponse {
  Turn toDomain() => Turn(
    conversationId: conversationId,
    status: _statusFromWire(status.toJson()),
    turnsLeft: userTurnsRemaining,
    reply: assistantMessage.toDomain(),
    userMessage: userMessage?.toDomain(),
  );
}

extension ConversationResponseMapper on api.ConversationResponse {
  Conversation toDomain() => Conversation(
    id: conversationId,
    title: title,
    status: _statusFromWire(status.toJson()),
    turnsLeft: userTurnsRemaining,
    messages: [for (final message in messages) message.toDomain()],
    createdAt: createdAt,
    updatedAt: updatedAt,
    completedAt: completedAt,
  );
}

extension ConversationSummaryResponseMapper on api.ConversationSummaryResponse {
  ConversationSummary toDomain() => ConversationSummary(
    id: conversationId,
    title: title,
    status: _statusFromWire(status.toJson()),
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}

extension ConversationPageResponseMapper on api.ConversationPageResponse {
  ConversationPage toDomain() => ConversationPage(
    items: [for (final item in items) item.toDomain()],
    pageIndex: page,
    hasMore: page + 1 < totalPages,
  );
}

extension SearchResultResponseMapper on api.SearchResultResponse {
  StylistSearch toDomain() => StylistSearch(
    id: searchId,
    position: position,
    title: title,
    forSomeoneElse: !matchProfile,
    status: switch (status.toJson()) {
      'SUCCEEDED' => SearchStatus.succeeded,
      'FAILED' => SearchStatus.failed,
      _ => SearchStatus.pending,
    },
    outfits: [for (final outfit in outfits) outfit.toDomain()],
  );
}

extension ConversationResultsResponseMapper on api.ConversationResultsResponse {
  StylistResults toDomain() => StylistResults(
    status: _statusFromWire(status.toJson()),
    searches: [for (final search in searches) search.toDomain()]
      ..sort((a, b) => a.position.compareTo(b.position)),
  );
}
