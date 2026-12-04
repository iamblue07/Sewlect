import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/features/stylist/presentation/controllers/stylist_landing_provider.dart';
import 'package:sewlect/features/stylist/presentation/widgets/stylist_chat_view.dart';
import 'package:sewlect/features/stylist/presentation/widgets/stylist_loading_view.dart';

class StylistPage extends ConsumerStatefulWidget {
  const new({
    required this.onOpenChat,
    required this.onOpenHistory,
    required this.onNewChat,
    required this.onOpenResults,
    this.fresh = false,
    this.draft,
    super.key,
  });

  final bool fresh;
  final String? draft;
  final ValueChanged<String> onOpenChat;
  final VoidCallback onOpenHistory;
  final void Function({String? draft}) onNewChat;
  final ValueChanged<String> onOpenResults;

  @override
  ConsumerState<StylistPage> createState() => _StylistPageState();
}

class _StylistPageState extends ConsumerState<StylistPage> {
  late bool _startScreen = widget.fresh;
  String? _resuming;

  void _resume(String conversationId) {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          _resuming == conversationId ||
          !TickerMode.valuesOf(context).enabled) {
        return;
      }
      _resuming = conversationId;
      widget.onOpenChat(conversationId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final visible = TickerMode.valuesOf(context).enabled;

    if (!_startScreen) {
      switch (ref.watch(stylistLandingProvider)) {
        case AsyncData(:final value?):
          if (visible && value != _resuming) {
            _resume(value);
          }
          return const StylistLoadingView();
        case AsyncData() || AsyncError():
          _startScreen = true;
        case AsyncLoading():
          return const StylistLoadingView();
      }
    }

    return StylistChatView(
      conversationId: null,
      initialDraft: widget.draft,
      onOpenHistory: widget.onOpenHistory,
      onNewChat: widget.onNewChat,
      onStarted: widget.onOpenChat,
      onOpenResults: widget.onOpenResults,
    );
  }
}
