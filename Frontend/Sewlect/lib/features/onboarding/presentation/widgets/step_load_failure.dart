import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/error/app_failure_messages.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class StepLoadFailure extends StatelessWidget {
  const new({
    required this.error,
    required this.retrying,
    required this.onRetry,
    super.key,
  });

  final Object error;
  final bool retrying;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final l10n = context.l10n;
    final failure = switch (error) {
      final AppFailure failure => failure,
      _ => const AppFailure.unexpected(),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          failure.userMessage(l10n),
          style: theme.text.body,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: theme.spacing.s16),
        SewlectButton.secondary(
          label: l10n.onboardingRetry,
          busy: retrying,
          busyLabel: l10n.onboardingLoading,
          onPressed: onRetry,
        ),
      ],
    );
  }
}
