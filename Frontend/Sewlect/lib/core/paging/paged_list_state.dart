import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';

part 'paged_list_state.freezed.dart';

/// The pages of a list loaded so far, and how loading the next one went.
@freezed
abstract class PagedListState<T> with _$PagedListState<T> {
  const factory({
    required List<T> items,
    required int totalCount,

    /// The page to load next, or null at the end of the list.
    int? nextPage,
    @Default(false) bool loadingMore,
    AppFailure? loadMoreFailure,
  }) = _PagedListState<T>;

  const new _();

  bool get hasMore => nextPage != null;

  bool get isEmpty => items.isEmpty && nextPage == null;
}
