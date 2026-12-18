import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/error/failure_error_state.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/feed/presentation/widgets/feed_exhausted.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

/// The foot of the list: it is loading more, it failed, or the server had
/// nothing new for now.
class FeedEnd extends StatelessWidget {
  const new({
    required this.loading,
    required this.onRetry,
    required this.onLookAgain,
    this.failure,
    this.exhausted = false,
    this.exhaustedAt,
    this.coolingDown = false,
    super.key,
  });

  final bool loading;
  final AppFailure? failure;
  final VoidCallback onRetry;
  final bool exhausted;

  /// Tells one end from the next, so a new one restarts the cooldown.
  final DateTime? exhaustedAt;

  /// "Look again" found nothing a moment ago and waits before the next try.
  final bool coolingDown;
  final VoidCallback onLookAgain;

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
    if (exhausted) {
      return FeedExhausted(
        key: ValueKey(exhaustedAt),
        busy: loading,
        coolingDown: coolingDown,
        onLookAgain: onLookAgain,
      );
    }
    return SewlectProgressBar(
      value: null,
      semanticLabel: context.l10n.failureRetrying,
    );
  }
}
