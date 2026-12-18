import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/feed/presentation/state/feed_entry.dart';

part 'feed_state.freezed.dart';

@freezed
abstract class FeedState with _$FeedState {
  const factory({
    required List<FeedEntry> entries,

    /// Null means the server had nothing at the last look, not that the feed
    /// is over: the next page then starts from the front again.
    String? nextCursor,
    @Default(false) bool loadingMore,
    AppFailure? loadMoreFailure,

    /// The server produced nothing new. Scrolling stops asking until the
    /// person looks again, pulls to refresh or comes back after a while.
    @Default(false) bool exhausted,
    DateTime? exhaustedAt,

    /// The end came back after the person looked again.
    @Default(false) bool exhaustedAfterLookingAgain,
  }) = _FeedState;
}
