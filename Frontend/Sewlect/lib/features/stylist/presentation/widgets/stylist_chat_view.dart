import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/failure_error_state.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/core/polling/polling_visibility.dart';
import 'package:sewlect/features/stylist/domain/enums/conversation_status.dart';
import 'package:sewlect/features/stylist/domain/models/conversation.dart';
import 'package:sewlect/features/stylist/presentation/controllers/stylist_chat_controller.dart';
import 'package:sewlect/features/stylist/presentation/controllers/stylist_results_controller.dart';
import 'package:sewlect/features/stylist/presentation/state/stylist_chat_state.dart';
import 'package:sewlect/features/stylist/presentation/widgets/stylist_footer.dart';
import 'package:sewlect/features/stylist/presentation/widgets/stylist_loading_view.dart';
import 'package:sewlect/features/stylist/presentation/widgets/stylist_search_section.dart';
import 'package:sewlect/features/stylist/presentation/widgets/stylist_start_view.dart';
import 'package:sewlect/features/stylist/presentation/widgets/stylist_thread.dart';
import 'package:sewlect/features/stylist/presentation/widgets/stylist_top_bar.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class StylistChatView extends ConsumerStatefulWidget {
  const new({
    required this.conversationId,
    required this.onOpenHistory,
    required this.onNewChat,
    required this.onStarted,
    required this.onOpenResults,
    this.initialDraft,
    super.key,
  });

  final String? conversationId;
  final String? initialDraft;
  final VoidCallback onOpenHistory;
  final void Function({String? draft}) onNewChat;
  final ValueChanged<String> onStarted;
  final ValueChanged<String> onOpenResults;

  @override
  ConsumerState<StylistChatView> createState() => _StylistChatViewState();
}

class _StylistChatViewState extends ConsumerState<StylistChatView> {
  late final TextEditingController _text = TextEditingController(
    text: widget.initialDraft,
  );
  final FocusNode _focus = FocusNode();
  final ScrollController _scroll = ScrollController();
  String? _announced;

  StylistChatControllerProvider get _provider =>
      stylistChatControllerProvider(widget.conversationId);

  StylistChatController get _controller => ref.read(_provider.notifier);

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _fill(String value) {
    _text.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }

  void _fillStarter(String starter) {
    _fill(starter);
    _focus.requestFocus();
  }

  Future<void> _send(String value) async {
    final controller = _controller;
    _text.clear();
    final sent = await controller.send(value);
    if (!sent && mounted && _text.text.isEmpty) {
      _fill(value);
    }
  }

  Future<void> _retry() async {
    final pending = ref.read(_provider).value?.pending?.text;
    if (pending == null) {
      return;
    }
    final controller = _controller;
    if (_text.text.trim() == pending) {
      _text.clear();
    }
    final sent = await controller.retry();
    if (!sent && mounted && _text.text.isEmpty) {
      _fill(pending);
    }
  }

  void _showNewest() {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients || _scroll.offset <= 0) {
        return;
      }
      final motion = context.sewlectMotion;
      if (motion.reduced) {
        _scroll.jumpTo(0);
        return;
      }
      _scroll.animateTo(
        0,
        duration: motion.duration(SewlectDuration.medium),
        curve: motion.curve,
      );
    });
  }

  void _announce(String startedId) {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          _announced == startedId ||
          !TickerMode.valuesOf(context).enabled) {
        return;
      }
      _announced = startedId;
      widget.onStarted(startedId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = _provider;
    final chat = ref.watch(provider);
    final l10n = context.l10n;
    final spacing = context.sewlect.spacing;
    final visible = TickerMode.valuesOf(context).enabled;

    ref.listen(provider, (previous, next) {
      final before = previous?.value;
      final after = next.value;
      if (before != null &&
          after != null &&
          (before.conversation?.messages.length !=
                  after.conversation?.messages.length ||
              before.pending != after.pending ||
              before.thinking != after.thinking)) {
        _showNewest();
      }
    });

    final startedId = chat.value?.startedId;
    if (visible && startedId != null && startedId != _announced) {
      _announce(startedId);
    }

    final header = StylistTopBar(
      title: l10n.stylistTitle,
      leading: SewlectIconButton.glass(
        icon: SewlectIconName.history,
        semanticLabel: l10n.stylistHistory,
        onPressed: widget.onOpenHistory,
      ),
      trailing: SewlectIconButton.glass(
        icon: SewlectIconName.plus,
        semanticLabel: l10n.stylistNewChat,
        onPressed: () {
          if (widget.conversationId == null) {
            _text.clear();
          }
          ref.invalidate(stylistChatControllerProvider(null));
          widget.onNewChat();
        },
      ),
    );

    final body = switch (chat) {
      AsyncValue(:final value?) => _content(value),
      AsyncValue(isLoading: false, :final error?) => [
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(spacing.screenGutter),
              child: FailureErrorState(
                error: error,
                retrying: false,
                onRetry: () => ref.invalidate(provider),
              ),
            ),
          ),
        ),
      ],
      _ => const [Expanded(child: StylistLoadingView())],
    };

    return PollingVisibility(
      subject: provider,
      onVisibility: (visible) => _controller.setVisible(visible: visible),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [header, ...body],
        ),
      ),
    );
  }

  bool _cardOffersNewChat(Conversation? conversation) =>
      switch (conversation?.status) {
        ConversationStatus.failed => true,
        ConversationStatus.complete => ref.watch(
          stylistResultsControllerProvider(conversation!.id)
              .select((results) => results.value?.entries.isEmpty ?? false),
        ),
        _ => false,
      };

  List<Widget> _content(StylistChatState state) {
    final conversation = state.conversation;
    return [
      Expanded(
        child: state.untouched
            ? StylistStartView(
                onStarter: state.pausedUntil == null ? _fillStarter : null,
              )
            : StylistThread(
                state: state,
                controller: _scroll,
                onFindOutfits: (messageId) =>
                    unawaited(_controller.confirm(messageId)),
                onKeepTalking: _focus.requestFocus,
                onRetry: () => unawaited(_retry()),
                search: conversation == null
                    ? null
                    : StylistSearchSection(
                        conversationId: conversation.id,
                        status: conversation.status,
                        slow: state.searchFailure != null,
                        onCheckAgain: _controller.checkSearchAgain,
                        onStartNew: () => widget.onNewChat(
                          draft: conversation.latestProposal?.title,
                        ),
                        onViewOutfits: () =>
                            widget.onOpenResults(conversation.id),
                      ),
              ),
      ),
      StylistFooter(
        state: state,
        controller: _text,
        focusNode: _focus,
        onSend: (value) => unawaited(_send(value)),
        onMakePlan: () => unawaited(_controller.requestPlan()),
        onPauseEnded: () => _controller.endPause(),
        cardOffersNewChat: _cardOffersNewChat(conversation),
      ),
    ];
  }
}
