import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/stylist/domain/models/conversation_summary.dart';

part 'stylist_history_state.freezed.dart';

@freezed
abstract class StylistHistoryState with _$StylistHistoryState {
  const factory({
    required List<ConversationSummary> items,
    int? nextPage,
    @Default(false) bool loadingMore,
    AppFailure? loadMoreFailure,
  }) = _StylistHistoryState;
}
