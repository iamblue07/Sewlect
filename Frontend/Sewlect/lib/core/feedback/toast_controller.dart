import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/error/app_failure_messages.dart';
import 'package:sewlect/core/feedback/toast_action.dart';
import 'package:sewlect/core/feedback/toast_request.dart';
import 'package:sewlect/core/feedback/toast_tone.dart';
import 'package:sewlect/core/l10n/localized_text.dart';

part 'toast_controller.g.dart';

@Riverpod(keepAlive: true)
class ToastController extends _$ToastController {
  int _nextId = 0;

  @override
  List<ToastRequest> build() => const [];

  void show(
    LocalizedText message, {
    ToastTone tone = ToastTone.info,
    String? correlationId,
    ToastAction? action,
    bool atTop = false,
  }) {
    state = [
      ...state,
      ToastRequest(
        id: _nextId++,
        message: message,
        tone: tone,
        correlationId: correlationId,
        action: action,
        atTop: atTop,
      ),
    ];
  }

  void showFailure(AppFailure failure) => show(
    failure.userMessage,
    tone: ToastTone.error,
    correlationId: failure.correlationId,
  );

  void dismiss(int id) {
    state = [
      for (final request in state)
        if (request.id != id) request,
    ];
  }
}
