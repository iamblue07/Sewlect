import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/feed/presentation/state/feed_entry.dart';

part 'feed_state.freezed.dart';

@freezed
abstract class FeedState with _$FeedState {
  const factory({
    required List<FeedEntry> entries,
    String? nextCursor,
    @Default(false) bool loadingMore,
    AppFailure? loadMoreFailure,
  }) = _FeedState;

  const new _();

  bool get reachedEnd => nextCursor == null;
}
