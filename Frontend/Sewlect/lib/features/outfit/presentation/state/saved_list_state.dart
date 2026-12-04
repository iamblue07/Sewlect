import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/outfit/domain/models/outfit.dart';

part 'saved_list_state.freezed.dart';

@freezed
abstract class SavedListState with _$SavedListState {
  const factory({
    required List<Outfit> outfits,
    required int totalCount,
    int? nextPage,
    @Default(false) bool loadingMore,
    AppFailure? loadMoreFailure,
    @Default(false) bool stale,
  }) = _SavedListState;

  const new _();

  bool get isEmpty => outfits.isEmpty && nextPage == null;
}
