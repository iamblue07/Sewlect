import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/error/app_failure_messages.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/core/session/session_state.dart';
import 'package:sewlect/features/profile/profile.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class LaunchPage extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.sewlect;
    final motion = context.sewlectMotion;
    final account = ref.watch(currentAccountProvider);
    final signedIn = ref.watch(sessionControllerProvider) is SessionSignedIn;
    final error = signedIn && account.hasError ? account.error : null;
    final failure = switch (error) {
      null => null,
      final AppFailure failure => failure,
      _ => const AppFailure.unexpected(),
    };

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 1, end: 0),
            duration: motion.duration(SewlectDuration.medium),
            curve: motion.curve,
            builder: (context, cover, _) => cover == 0
                ? const SizedBox.shrink()
                : ColoredBox(
                    color: theme.colors.canvas.withValues(alpha: cover),
                  ),
          ),
          _LaunchContent(
            failure: failure,
            retrying: account.isLoading,
            onRetry: () =>
                unawaited(ref.read(currentAccountProvider.notifier).refresh()),
          ),
        ],
      ),
    );
  }
}

class _LaunchContent extends StatelessWidget {
  const new({
    required this.failure,
    required this.retrying,
    required this.onRetry,
  });

  final AppFailure? failure;
  final bool retrying;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final failure = this.failure;
    return Column(
      children: [
        const Spacer(),
        SewlectMark(size: theme.brand.launchMarkSize),
        Expanded(
          child: failure == null
              ? const SizedBox.shrink()
              : Padding(
                  padding: EdgeInsets.fromLTRB(
                    spacing.screenGutter,
                    spacing.s24,
                    spacing.screenGutter,
                    spacing.s24,
                  ),
                  child: Column(
                    children: [
                      Text(
                        failure.userMessage(l10n),
                        style: theme.text.body,
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: spacing.s16),
                      SewlectButton.primary(
                        label: l10n.launchRetry,
                        busy: retrying,
                        busyLabel: l10n.launchRetrying,
                        onPressed: onRetry,
                      ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}
