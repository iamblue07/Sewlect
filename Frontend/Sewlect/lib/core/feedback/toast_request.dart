import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/core/feedback/toast_action.dart';
import 'package:sewlect/core/feedback/toast_tone.dart';
import 'package:sewlect/core/l10n/localized_text.dart';

part 'toast_request.freezed.dart';

@freezed
abstract class ToastRequest with _$ToastRequest {
  const factory({
    required int id,
    required LocalizedText message,
    required ToastTone tone,
    String? correlationId,
    ToastAction? action,

    /// Shown at the top of the screen, clear of the buttons at the bottom.
    @Default(false) bool atTop,
  }) = _ToastRequest;
}
