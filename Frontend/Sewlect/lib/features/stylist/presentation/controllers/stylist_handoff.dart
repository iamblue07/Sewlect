import 'package:sewlect/features/stylist/domain/models/conversation.dart';
import 'package:sewlect/features/stylist/domain/models/stylist_results.dart';

class StylistHandoff {
  final Map<String, Conversation> _conversations = {};
  final Map<String, StylistResults> _results = {};

  void offerConversation(Conversation conversation) {
    _conversations[conversation.id] = conversation;
  }

  Conversation? takeConversation(String conversationId) =>
      _conversations.remove(conversationId);

  void offerResults(String conversationId, StylistResults results) {
    _results[conversationId] = results;
  }

  StylistResults? takeResults(String conversationId) =>
      _results.remove(conversationId);
}
