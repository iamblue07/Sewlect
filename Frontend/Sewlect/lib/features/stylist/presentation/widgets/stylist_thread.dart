import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/stylist/domain/enums/conversation_status.dart';
import 'package:sewlect/features/stylist/domain/enums/message_role.dart';
import 'package:sewlect/features/stylist/domain/models/conversation.dart';
import 'package:sewlect/features/stylist/domain/models/stylist_message.dart';
import 'package:sewlect/features/stylist/presentation/state/stylist_activity.dart';
import 'package:sewlect/features/stylist/presentation/state/stylist_chat_state.dart';
import 'package:sewlect/features/stylist/presentation/widgets/stylist_plan.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

typedef _Turn = ({
  String key,
  ThreadAnchor anchor,
  String? semanticLabel,
  Widget child,
});

class StylistThread extends StatelessWidget {
  const new({
    required this.state,
    required this.controller,
    required this.onFindOutfits,
    required this.onKeepTalking,
    required this.onRetry,
    this.search,
    super.key,
  });

  final StylistChatState state;
  final ScrollController controller;
  final ValueChanged<String> onFindOutfits;
  final VoidCallback onKeepTalking;
  final VoidCallback onRetry;
  final Widget? search;

  @override
  Widget build(BuildContext context) {
    final spacing = context.sewlect.spacing;
    final turns = _turns(context);
    bool anchored(_Turn turn) => turn.anchor != ThreadAnchor.none;
    final firstAnchored = turns.indexWhere(anchored);
    final lastAnchored = turns.lastIndexWhere(anchored);

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: context.l10n.stylistThreadLabel,
      child: ListView.builder(
        controller: controller,
        reverse: true,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.symmetric(
          horizontal: spacing.screenGutter,
          vertical: spacing.s8,
        ),
        itemCount: turns.length,
        findChildIndexCallback: (key) {
          final index = turns.indexWhere((turn) => ValueKey(turn.key) == key);
          return index < 0 ? null : turns.length - 1 - index;
        },
        itemBuilder: (context, position) {
          final index = turns.length - 1 - position;
          final turn = turns[index];
          return ThreadRail(
            key: ValueKey(turn.key),
            anchor: turn.anchor,
            connectAbove: index > firstAnchored && index <= lastAnchored,
            connectBelow: index >= firstAnchored && index < lastAnchored,
            semanticLabel: turn.semanticLabel,
            child: turn.child,
          );
        },
      ),
    );
  }

  List<_Turn> _turns(BuildContext context) {
    final l10n = context.l10n;
    final conversation = state.conversation;
    final pending = state.pending;
    final search = this.search;

    return [
      if (conversation != null)
        for (final message in conversation.messages)
          ..._messageTurns(conversation, message),
      if (pending != null)
        (
          key: 'pending',
          anchor: ThreadAnchor.none,
          semanticLabel: null,
          child: ChatBubble.user(
            text: pending.text,
            sending: !pending.failed,
            failedMessage: pending.failed ? l10n.stylistNotSent : null,
            retryLabel: l10n.failureRetry,
            onRetry: onRetry,
          ),
        ),
      if (state.thinking)
        (
          key: 'thinking',
          anchor: ThreadAnchor.thinking,
          semanticLabel: l10n.stylistThinking,
          child: const SizedBox.shrink(),
        ),
      if (search != null &&
          conversation != null &&
          conversation.status != ConversationStatus.open)
        (
          key: 'search',
          anchor: ThreadAnchor.orb,
          semanticLabel: null,
          child: search,
        ),
    ];
  }

  Iterable<_Turn> _messageTurns(
    Conversation conversation,
    StylistMessage message,
  ) {
    if (message.role == MessageRole.user) {
      return [
        (
          key: message.id,
          anchor: ThreadAnchor.none,
          semanticLabel: null,
          child: ChatBubble.user(text: message.content),
        ),
      ];
    }
    final proposal = message.proposal;
    final spoken = message.content.isNotEmpty;
    return [
      if (spoken)
        (
          key: message.id,
          anchor: ThreadAnchor.orb,
          semanticLabel: null,
          child: ChatBubble.assistant(text: message.content),
        ),
      if (proposal != null)
        (
          key: '${message.id}/plan',
          anchor: spoken ? ThreadAnchor.none : ThreadAnchor.orb,
          semanticLabel: null,
          child: StylistPlan(
            proposal: proposal,
            standing: conversation.standingOf(message),
            busy: state.busy,
            confirming: state.activity == StylistActivity.confirming,
            onFindOutfits: () => onFindOutfits(message.id),
            onKeepTalking: onKeepTalking,
          ),
        ),
    ];
  }
}
