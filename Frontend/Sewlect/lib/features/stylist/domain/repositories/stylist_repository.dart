import 'package:sewlect/features/stylist/domain/models/conversation.dart';
import 'package:sewlect/features/stylist/domain/models/conversation_page.dart';
import 'package:sewlect/features/stylist/domain/models/conversation_summary.dart';
import 'package:sewlect/features/stylist/domain/models/stylist_results.dart';
import 'package:sewlect/features/stylist/domain/models/turn.dart';

abstract interface class StylistRepository {
  Future<Turn> start(String message);

  Future<Turn> send(String conversationId, String content);

  Future<Turn> requestPlan(String conversationId);

  Future<ConversationSummary> confirm(String conversationId, String messageId);

  Future<StylistResults> results(String conversationId);

  Future<Conversation> conversation(String conversationId);

  Future<ConversationPage> history({required int pageIndex, required int size});

  Future<void> delete(String conversationId);

  Future<DateTime?> pausedUntil();
}
