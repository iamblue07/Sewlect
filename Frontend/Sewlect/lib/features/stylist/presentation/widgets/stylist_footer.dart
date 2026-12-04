import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/stylist/domain/enums/conversation_status.dart';
import 'package:sewlect/features/stylist/domain/models/message_draft.dart';
import 'package:sewlect/features/stylist/presentation/state/stylist_chat_state.dart';
import 'package:sewlect/features/stylist/presentation/state/stylist_notice.dart';
import 'package:sewlect/features/stylist/presentation/state/stylist_tuning.dart';
import 'package:sewlect/features/stylist/presentation/widgets/stylist_pause_notice.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class StylistFooter extends StatelessWidget {
  const new({
    required this.state,
    required this.controller,
    required this.focusNode,
    required this.onSend,
    required this.onMakePlan,
    required this.onPauseEnded,
    required this.cardOffersNewChat,
    super.key,
  });

  final StylistChatState state;
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onSend;
  final VoidCallback onMakePlan;
  final VoidCallback onPauseEnded;
  final bool cardOffersNewChat;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final conversation = state.conversation;
    final status = conversation?.status;

    if (status == ConversationStatus.executing) {
      return SizedBox(height: MediaQuery.paddingOf(context).bottom);
    }

    final turnsLeft = conversation?.turnsLeft;
    final spent = turnsLeft != null && turnsLeft <= 0;
    final canAskForPlan = conversation?.canAskForPlan ?? false;
    final pausedUntil = state.pausedUntil;
    final notice = switch (state.notice) {
      StylistNotice.blocked => l10n.stylistBlocked,
      StylistNotice.limit => l10n.stylistLimit,
      StylistNotice.dailyChats => l10n.stylistDailyChats,
      null => null,
    };

    Widget line(String text) =>
        Text(text, style: theme.text.bodyMuted, textAlign: TextAlign.center);

    final List<Widget> children;
    if (status == ConversationStatus.complete ||
        status == ConversationStatus.failed) {
      children = [if (!cardOffersNewChat) line(l10n.stylistClosed)];
    } else if (pausedUntil != null) {
      children = [
        StylistPauseNotice(until: pausedUntil, onEnded: onPauseEnded),
      ];
    } else if (spent) {
      children = [
        if (canAskForPlan)
          SewlectButton.primary(
            label: l10n.stylistMakePlan,
            onPressed: state.busy ? null : onMakePlan,
            expand: true,
          )
        else
          line(l10n.stylistNoTurnsLeft),
      ];
    } else {
      children = [
        if (canAskForPlan) ...[
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: SewlectChip.action(
              label: l10n.stylistMakePlan,
              onPressed: state.busy ? null : onMakePlan,
            ),
          ),
          SizedBox(height: spacing.s8),
        ],
        SewlectComposer(
          controller: controller,
          focusNode: focusNode,
          hint: l10n.stylistComposerHint,
          fieldLabel: l10n.stylistFieldLabel,
          sendLabel: l10n.stylistSend,
          busyLabel: l10n.stylistSending,
          busy: state.busy,
          maxLength: MessageDraft.maxLength,
          onSend: onSend,
        ),
        if (turnsLeft != null && turnsLeft <= StylistTuning.counterFrom) ...[
          SizedBox(height: spacing.s4),
          Text(
            l10n.stylistTurnsLeft(turnsLeft),
            style: turnsLeft <= StylistTuning.counterEmphasisFrom
                ? theme.text.labelStrong.copyWith(color: theme.colors.deepBlue)
                : theme.text.labelMuted,
            textAlign: TextAlign.center,
          ),
        ],
      ];
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(
        spacing.screenGutter,
        spacing.s4,
        spacing.screenGutter,
        MediaQuery.paddingOf(context).bottom + spacing.s8,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...children,
          if (notice != null) ...[
            SizedBox(height: spacing.s8),
            SewlectNotice(message: notice),
          ],
        ],
      ),
    );
  }
}
