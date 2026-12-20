import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/core/paging/paged_list_state.dart';
import 'package:sewlect/features/outfit/domain/models/outfit.dart';

part 'saved_list_state.freezed.dart';

@freezed
abstract class SavedListState with _$SavedListState {
  const factory({
    required PagedListState<Outfit> outfits,

    /// An outfit changed elsewhere, so the list is read again when shown.
    @Default(false) bool stale,
  }) = _SavedListState;
}
