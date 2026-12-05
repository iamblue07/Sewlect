import 'package:freezed_annotation/freezed_annotation.dart';

part 'tryon_viewer_state.freezed.dart';

@freezed
abstract class TryonViewerState with _$TryonViewerState {
  const factory({
    required Uri imageUrl,
    @Default(false) bool imageFailed,
    @Default(false) bool saving,
    @Default(false) bool sharing,
  }) = _TryonViewerState;
}
