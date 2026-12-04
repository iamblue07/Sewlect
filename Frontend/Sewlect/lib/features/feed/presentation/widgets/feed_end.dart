import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/error/failure_error_state.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class FeedEnd extends StatelessWidget {
  const new({
    required this.loading,
    required this.onRetry,
    this.failure,
    super.key,
  });

  final bool loading;
  final AppFailure? failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final failure = this.failure;
    if (failure != null) {
      return FailureErrorState(
        error: failure,
        retrying: loading,
        onRetry: onRetry,
      );
    }
    return SewlectProgressBar(
      value: null,
      semanticLabel: context.l10n.failureRetrying,
    );
  }
}
