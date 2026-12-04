import 'dart:async';

import 'package:clock/clock.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/polling/app_foreground_provider.dart';
import 'package:sewlect/core/polling/poller.dart';
import 'package:sewlect/core/polling/visible_foreground.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';
import 'package:sewlect/features/stylist/data/repositories/stylist_repository_provider.dart';
import 'package:sewlect/features/stylist/domain/enums/conversation_status.dart';
import 'package:sewlect/features/stylist/domain/models/conversation.dart';
import 'package:sewlect/features/stylist/domain/models/message_draft.dart';
import 'package:sewlect/features/stylist/domain/models/stylist_results.dart';
import 'package:sewlect/features/stylist/presentation/controllers/stylist_handoff_provider.dart';
import 'package:sewlect/features/stylist/presentation/state/pending_message.dart';
import 'package:sewlect/features/stylist/presentation/state/stylist_activity.dart';
import 'package:sewlect/features/stylist/presentation/state/stylist_chat_state.dart';
import 'package:sewlect/features/stylist/presentation/state/stylist_notice.dart';
import 'package:sewlect/features/stylist/presentation/state/stylist_tuning.dart';

part 'stylist_chat_controller.g.dart';

@Riverpod(retry: noAutomaticRetry)
class StylistChatController extends _$StylistChatController {
  late VisibleForeground _gate;
  StreamSubscription<StylistResults>? _polling;
  bool _visible = true;

  @override
  FutureOr<StylistChatState> build(String? conversationId) {
    final gate = VisibleForeground(ref.watch(appForegroundProvider))
      ..visible = _visible;
    _gate = gate;
    _polling = null;
    ref.onDispose(() {
      _stopPolling();
      gate.dispose();
    });
    if (conversationId == null) {
      unawaited(_refreshPause());
      return const StylistChatState();
    }
    final offered = ref
        .read(stylistHandoffProvider)
        .takeConversation(conversationId);
    if (offered != null) {
      unawaited(_refreshPause());
      return _opened(offered);
    }
    final pause = _pausedUntil();
    return ref
        .watch(stylistRepositoryProvider)
        .conversation(conversationId)
        .then(
          (conversation) async =>
              _opened(conversation).copyWith(pausedUntil: await pause),
        );
  }

  Future<bool> send(String raw) async {
    final current = state.value;
    final text = MessageDraft.sendable(raw);
    if (current == null || current.busy || text == null) {
      return false;
    }
    final conversation = current.conversation;
    if (conversation != null &&
        (!conversation.isOpen || conversation.turnsLeft <= 0)) {
      return false;
    }
    state = AsyncData(
      current.copyWith(
        activity: StylistActivity.sending,
        pending: PendingMessage(text: text),
        notice: null,
      ),
    );
    final repository = ref.read(stylistRepositoryProvider);
    try {
      final turn = conversation == null
          ? await repository.start(text)
          : await repository.send(conversation.id, text);
      if (!ref.mounted) {
        return true;
      }
      final next =
          conversation?.afterTurn(turn) ?? Conversation.startedBy(turn);
      if (conversationId == null) {
        ref.read(stylistHandoffProvider).offerConversation(next);
      }
      _update(
        (latest) => latest.copyWith(
          conversation: next,
          pending: null,
          activity: StylistActivity.idle,
          pausedUntil: null,
          startedId: conversationId == null ? next.id : null,
        ),
      );
      unawaited(_refreshPause());
      return true;
    } on AppFailure catch (error) {
      if (ref.mounted) {
        await _sendFailed(error);
      }
      return false;
    }
  }

  Future<bool> retry() async {
    final pending = state.value?.pending;
    return pending != null && pending.failed && await send(pending.text);
  }

  Future<void> requestPlan() async {
    final current = state.value;
    final conversation = current?.conversation;
    if (current == null ||
        conversation == null ||
        current.busy ||
        !conversation.isOpen) {
      return;
    }
    state = AsyncData(
      current.copyWith(
        activity: StylistActivity.proposing,
        pending: null,
        notice: null,
      ),
    );
    try {
      final turn = await ref
          .read(stylistRepositoryProvider)
          .requestPlan(conversation.id);
      _update(
        (latest) => latest.copyWith(
          conversation: conversation.afterTurn(turn),
          activity: StylistActivity.idle,
        ),
      );
      unawaited(_refreshPause());
    } on AppFailure catch (error) {
      if (ref.mounted) {
        await _actionFailed(error);
      }
    }
  }

  Future<void> confirm(String messageId) async {
    final current = state.value;
    final conversation = current?.conversation;
    if (current == null ||
        conversation == null ||
        current.busy ||
        !conversation.isOpen) {
      return;
    }
    state = AsyncData(
      current.copyWith(
        activity: StylistActivity.confirming,
        pending: null,
        notice: null,
      ),
    );
    try {
      final summary = await ref
          .read(stylistRepositoryProvider)
          .confirm(conversation.id, messageId);
      if (!ref.mounted) {
        return;
      }
      _update(
        (latest) => latest.copyWith(
          activity: StylistActivity.idle,
          searchFailure: null,
          conversation: conversation.copyWith(
            status: summary.status,
            title: summary.title ?? conversation.title,
            updatedAt: summary.updatedAt,
          ),
        ),
      );
      if (summary.status == ConversationStatus.executing) {
        _watchSearch(conversation.id);
      }
    } on AppFailure catch (error) {
      if (ref.mounted) {
        await _actionFailed(error);
      }
    }
  }

  void checkSearchAgain() {
    final conversation = state.value?.conversation;
    if (conversation?.status != ConversationStatus.executing) {
      return;
    }
    _update((latest) => latest.copyWith(searchFailure: null));
    _watchSearch(conversation!.id);
  }

  void setVisible({required bool visible}) {
    _visible = visible;
    _gate.visible = visible;
  }

  void endPause() => _update((latest) => latest.copyWith(pausedUntil: null));

  Future<DateTime?> _pausedUntil() async {
    try {
      final until = await ref.read(stylistRepositoryProvider).pausedUntil();
      return until != null && until.isAfter(clock.now()) ? until : null;
    } on AppFailure {
      return null;
    }
  }

  Future<void> _refreshPause() async {
    final until = await _pausedUntil();
    if (until != null) {
      _update((latest) => latest.copyWith(pausedUntil: until, notice: null));
    }
  }

  StylistChatState _opened(Conversation conversation) {
    if (conversation.status == ConversationStatus.executing) {
      _watchSearch(conversation.id);
    }
    return StylistChatState(conversation: conversation);
  }

  Future<void> _sendFailed(AppFailure error) async {
    switch (error) {
      case ContentBlockedFailure():
        await _refuseMessage(StylistNotice.blocked);
      case RateLimitedFailure():
        await _refuseMessage(
          state.value?.conversation == null
              ? StylistNotice.dailyChats
              : StylistNotice.limit,
        );
      case ConflictFailure():
        _dropPending(null);
        await _reload();
      default:
        _update(
          (latest) => latest.copyWith(
            activity: StylistActivity.idle,
            pending: latest.pending?.copyWith(failed: true),
          ),
        );
    }
  }

  Future<void> _refuseMessage(StylistNotice notice) async {
    final until = await _pausedUntil();
    _dropPending(until == null ? notice : null, pausedUntil: until);
  }

  void _dropPending(StylistNotice? notice, {DateTime? pausedUntil}) {
    _update(
      (latest) => latest.copyWith(
        activity: StylistActivity.idle,
        pending: null,
        notice: notice,
        pausedUntil: pausedUntil,
      ),
    );
  }

  Future<void> _refuseAction(StylistNotice notice) async {
    final until = await _pausedUntil();
    _update(
      (latest) => latest.copyWith(
        notice: until == null ? notice : null,
        pausedUntil: until,
      ),
    );
  }

  Future<void> _actionFailed(AppFailure error) async {
    _update((latest) => latest.copyWith(activity: StylistActivity.idle));
    switch (error) {
      case ConflictFailure():
        await _reload();
      case RateLimitedFailure():
        await _refuseAction(StylistNotice.limit);
      case ContentBlockedFailure():
        await _refuseAction(StylistNotice.blocked);
      default:
        ref.read(toastControllerProvider.notifier).showFailure(error);
    }
  }

  Future<void> _reload() async {
    final id = state.value?.conversation?.id;
    if (id == null) {
      return;
    }
    try {
      final conversation = await ref
          .read(stylistRepositoryProvider)
          .conversation(id);
      if (!ref.mounted) {
        return;
      }
      _update((latest) => latest.copyWith(conversation: conversation));
      if (conversation.status == ConversationStatus.executing) {
        _watchSearch(id);
      }
    } on AppFailure catch (error) {
      if (ref.mounted) {
        ref.read(toastControllerProvider.notifier).showFailure(error);
      }
    }
  }

  void _watchSearch(String id) {
    if (_polling != null) {
      return;
    }
    _polling = Poller(foreground: _gate)
        .poll<StylistResults>(
          fetch: () => ref.read(stylistRepositoryProvider).results(id),
          isTerminal: (results) =>
              results.status != ConversationStatus.executing,
          cadence: StylistTuning.cadence,
        )
        .listen((results) => _onPolled(id, results), onError: _onPollError);
  }

  void _stopPolling() {
    unawaited(_polling?.cancel());
    _polling = null;
  }

  void _onPolled(String id, StylistResults results) {
    if (!ref.mounted || results.status == ConversationStatus.executing) {
      return;
    }
    _polling = null;
    if (results.status == ConversationStatus.open) {
      unawaited(_reload());
      return;
    }
    if (results.status == ConversationStatus.complete) {
      ref.read(stylistHandoffProvider).offerResults(id, results);
    }
    _update(
      (latest) => latest.copyWith(
        conversation: latest.conversation?.copyWith(status: results.status),
      ),
    );
  }

  void _onPollError(Object error) {
    _polling = null;
    _update(
      (latest) => latest.copyWith(
        searchFailure: error is AppFailure
            ? error
            : const AppFailure.unexpected(),
      ),
    );
  }

  void _update(StylistChatState Function(StylistChatState latest) change) {
    if (!ref.mounted) {
      return;
    }
    final latest = state.value;
    if (latest != null) {
      state = AsyncData(change(latest));
    }
  }
}
