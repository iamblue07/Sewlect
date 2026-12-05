import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/error/app_failure_messages.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class FailureErrorState extends StatelessWidget {
  const new({
    required this.error,
    required this.retrying,
    required this.onRetry,
    this.compact = false,
    super.key,
  });

  final Object error;
  final bool retrying;
  final VoidCallback onRetry;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = switch (error) {
      final AppFailure failure => failure,
      _ => const AppFailure.unexpected(),
    };
    return SewlectErrorState(
      message: failure.userMessage(l10n),
      retryLabel: l10n.failureRetry,
      busyLabel: l10n.failureRetrying,
      retrying: retrying,
      onRetry: onRetry,
      compact: compact,
      detailsLabel: l10n.toastDetails,
      hideDetailsLabel: l10n.toastHideDetails,
      detail: switch (failure.correlationId) {
        final id? => l10n.toastReference(id),
        null => null,
      },
    );
  }
}
