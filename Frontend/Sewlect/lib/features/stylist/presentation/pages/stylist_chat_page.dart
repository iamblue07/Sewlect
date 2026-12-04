import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/features/stylist/presentation/controllers/stylist_deletions.dart';
import 'package:sewlect/features/stylist/presentation/widgets/stylist_chat_view.dart';

class StylistChatPage extends ConsumerWidget {
  const new({
    required this.conversationId,
    required this.onOpenChat,
    required this.onOpenHistory,
    required this.onNewChat,
    required this.onOpenResults,
    super.key,
  });

  final String conversationId;
  final ValueChanged<String> onOpenChat;
  final VoidCallback onOpenHistory;
  final void Function({String? draft}) onNewChat;
  final ValueChanged<String> onOpenResults;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deleted = ref.watch(
      stylistDeletionsProvider.select((ids) => ids.contains(conversationId)),
    );
    final shown = deleted ? null : conversationId;
    return StylistChatView(
      key: ValueKey(shown),
      conversationId: shown,
      onOpenHistory: onOpenHistory,
      onNewChat: onNewChat,
      onStarted: onOpenChat,
      onOpenResults: onOpenResults,
    );
  }
}
