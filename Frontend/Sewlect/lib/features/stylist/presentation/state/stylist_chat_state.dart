import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/stylist/domain/models/conversation.dart';
import 'package:sewlect/features/stylist/presentation/state/pending_message.dart';
import 'package:sewlect/features/stylist/presentation/state/stylist_activity.dart';
import 'package:sewlect/features/stylist/presentation/state/stylist_notice.dart';

part 'stylist_chat_state.freezed.dart';

@freezed
abstract class StylistChatState with _$StylistChatState {
  const factory({
    Conversation? conversation,
    PendingMessage? pending,
    @Default(StylistActivity.idle) StylistActivity activity,
    StylistNotice? notice,
    DateTime? pausedUntil,
    AppFailure? searchFailure,
    String? startedId,
  }) = _StylistChatState;

  const new _();

  bool get busy => activity != StylistActivity.idle;

  bool get thinking =>
      activity == StylistActivity.sending ||
      activity == StylistActivity.proposing;

  bool get untouched => conversation == null && pending == null;
}
