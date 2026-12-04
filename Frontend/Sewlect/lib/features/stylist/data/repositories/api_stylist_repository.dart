import 'package:sewlect/core/network/guard_api_call.dart';
import 'package:sewlect/features/stylist/data/mappers/stylist_mapper.dart';
import 'package:sewlect/features/stylist/domain/models/conversation.dart';
import 'package:sewlect/features/stylist/domain/models/conversation_page.dart';
import 'package:sewlect/features/stylist/domain/models/conversation_summary.dart';
import 'package:sewlect/features/stylist/domain/models/stylist_results.dart';
import 'package:sewlect/features/stylist/domain/models/turn.dart';
import 'package:sewlect/features/stylist/domain/repositories/stylist_repository.dart';
import 'package:sewlect_api/sewlect_api.dart';

final class ApiStylistRepository implements StylistRepository {
  new({required this._client});

  final StylistClient _client;

  @override
  Future<Turn> start(String message) async => (await guardApiCall(
    () => _client.start(body: StartConversationRequest(message: message)),
  )).toDomain();

  @override
  Future<Turn> send(String conversationId, String content) async =>
      (await guardApiCall(
        () => _client.sendMessage(
          conversationId: conversationId,
          body: SendMessageRequest(content: content),
        ),
      )).toDomain();

  @override
  Future<Turn> requestPlan(String conversationId) async => (await guardApiCall(
    () => _client.requestProposal(conversationId: conversationId),
  )).toDomain();

  @override
  Future<ConversationSummary> confirm(
    String conversationId,
    String messageId,
  ) async => (await guardApiCall(
    () => _client.confirm(
      conversationId: conversationId,
      body: ConfirmProposalRequest(messageId: messageId),
    ),
  )).toDomain();

  @override
  Future<StylistResults> results(String conversationId) async =>
      (await guardApiCall(
        () => _client.results(conversationId: conversationId),
      )).toDomain();

  @override
  Future<Conversation> conversation(String conversationId) async =>
      (await guardApiCall(() => _client.get2(conversationId: conversationId)))
          .toDomain();

  @override
  Future<ConversationPage> history({
    required int pageIndex,
    required int size,
  }) async =>
      (await guardApiCall(() => _client.list(page: pageIndex, size: size)))
          .toDomain();

  @override
  Future<void> delete(String conversationId) =>
      guardApiCall(() => _client.delete(conversationId: conversationId));

  @override
  Future<DateTime?> pausedUntil() async =>
      (await guardApiCall(_client.getStylistStatus)).pausedUntil;
}
