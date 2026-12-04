import 'package:sewlect/features/stylist/domain/models/conversation_summary.dart';

abstract final class LandingChoice {
  static String? resumeId(List<ConversationSummary> history) {
    final latest = history.firstOrNull;
    return latest != null && latest.status.resumable ? latest.id : null;
  }
}
