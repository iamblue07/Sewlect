import 'package:sewlect/core/paging/paged.dart';
import 'package:sewlect/features/stylist/domain/enums/conversation_status.dart';
import 'package:sewlect/features/stylist/domain/models/conversation.dart';
import 'package:sewlect/features/stylist/domain/models/conversation_summary.dart';
import 'package:sewlect/features/stylist/domain/models/stylist_results.dart';
import 'package:sewlect/features/stylist/domain/models/turn.dart';
import 'package:sewlect/features/stylist/domain/repositories/stylist_repository.dart';

import 'stylist_fixtures.dart';

final class FakeStylistRepository implements StylistRepository {
  new({this.summaries = const []});

  List<ConversationSummary> summaries;
  final List<String> calls = [];

  Future<Turn> Function(String message)? startHandler;
  Future<Turn> Function(String id, String content)? sendHandler;
  Future<Turn> Function(String id)? planHandler;
  Future<ConversationSummary> Function(String id, String messageId)?
  confirmHandler;
  Future<StylistResults> Function(String id)? resultsHandler;
  Future<Conversation> Function(String id)? conversationHandler;
  Future<Paged<ConversationSummary>> Function(int pageIndex, int size)?
  historyHandler;
  Future<void> Function(String id)? deleteHandler;
  Future<DateTime?> Function()? pausedHandler;

  int countOf(String call) => calls.where((made) => made == call).length;

  static Paged<ConversationSummary> pageOf(
    List<ConversationSummary> all,
    int index,
    int size,
  ) => Paged(
    items: all.skip(index * size).take(size).toList(),
    pageIndex: index,
    totalCount: all.length,
    hasMore: (index + 1) * size < all.length,
  );

  @override
  Future<Turn> start(String message) {
    calls.add('start:$message');
    return startHandler?.call(message) ??
        Future.value(testTurn(sent: message, turnsLeft: 14));
  }

  @override
  Future<Turn> send(String conversationId, String content) {
    calls.add('send:$conversationId:$content');
    return sendHandler?.call(conversationId, content) ??
        Future.value(testTurn(conversationId: conversationId, sent: content));
  }

  @override
  Future<Turn> requestPlan(String conversationId) {
    calls.add('plan:$conversationId');
    return planHandler?.call(conversationId) ??
        Future.value(
          testTurn(conversationId: conversationId, proposal: testProposal),
        );
  }

  @override
  Future<ConversationSummary> confirm(String conversationId, String messageId) {
    calls.add('confirm:$conversationId:$messageId');
    return confirmHandler?.call(conversationId, messageId) ??
        Future.value(
          testSummary(
            id: conversationId,
            status: ConversationStatus.executing,
            title: testProposal.title,
          ),
        );
  }

  @override
  Future<StylistResults> results(String conversationId) {
    calls.add('results:$conversationId');
    return resultsHandler?.call(conversationId) ?? Future.value(testResults());
  }

  @override
  Future<Conversation> conversation(String conversationId) {
    calls.add('conversation:$conversationId');
    return conversationHandler?.call(conversationId) ??
        Future.value(testConversation(id: conversationId));
  }

  @override
  Future<Paged<ConversationSummary>> history({
    required int pageIndex,
    required int size,
  }) {
    calls.add('history:$pageIndex:$size');
    return historyHandler?.call(pageIndex, size) ??
        Future.value(pageOf(summaries, pageIndex, size));
  }

  @override
  Future<void> delete(String conversationId) {
    calls.add('delete:$conversationId');
    return deleteHandler?.call(conversationId) ?? Future.value();
  }

  @override
  Future<DateTime?> pausedUntil() => pausedHandler?.call() ?? Future.value();
}
