import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/onboarding/domain/enums/onboarding_step.dart';
import 'package:sewlect/features/onboarding/presentation/controllers/style_step_controller.dart';
import 'package:sewlect/features/onboarding/presentation/state/onboarding_message_text.dart';
import 'package:sewlect/features/onboarding/presentation/state/style_step_state.dart';
import 'package:sewlect/features/onboarding/presentation/widgets/onboarding_block.dart';
import 'package:sewlect/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:sewlect/features/onboarding/presentation/widgets/step_load_failure.dart';
import 'package:sewlect/features/profile/profile.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class OnboardingStylePage extends ConsumerWidget {
  const new({required this.onBack, super.key});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final step = ref.watch(styleStepControllerProvider);
    final controller = ref.read(styleStepControllerProvider.notifier);
    final value = step.value;
    return OnboardingScaffold(
      step: OnboardingStep.style,
      title: l10n.onboardingStyleTitle,
      lead: l10n.onboardingStyleLead,
      onBack: onBack,
      body: switch (step) {
        AsyncValue(:final value?) => _StyleStepBody(state: value),
        AsyncValue(:final error?) => StepLoadFailure(
          error: error,
          retrying: step.isLoading,
          onRetry: () => ref.invalidate(styleStepControllerProvider),
        ),
        _ => SewlectProgressBar(
          value: null,
          semanticLabel: l10n.onboardingLoading,
        ),
      },
      footer: value == null
          ? null
          : SewlectButton.primary(
              label: l10n.onboardingContinue,
              busy: value.submitting,
              busyLabel: l10n.onboardingSaving,
              expand: true,
              onPressed: () => unawaited(controller.submit()),
            ),
    );
  }
}

class _StyleStepBody extends ConsumerWidget {
  const new({required this.state});

  final StyleStepState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final controller = ref.read(styleStepControllerProvider.notifier);
    final budget = state.budget;
    final pieceCap = state.pieceCap;
    final stylesMessage = state.stylesMessage;

    String valueLabel(int index) => switch (BudgetScale.valueAt(index)) {
      final amount? => l10n.onboardingEuroAmount(amount),
      null => l10n.onboardingNoLimit,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OnboardingBlock(
          heading: l10n.onboardingBudgetHeading,
          trailing: budget == null
              ? Text(
                  l10n.onboardingNoLimit,
                  style: theme.text.title.copyWith(color: theme.colors.azure),
                )
              : SewlectPrice(budget, size: SewlectPriceSize.large),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SewlectTapeSlider(
                stops: BudgetScale.stops,
                index: state.budgetIndex,
                onChanged: controller.changeBudget,
                semanticLabel: l10n.onboardingBudgetHeading,
                valueLabelOf: valueLabel,
                startLabel: l10n.onboardingEuroAmount(BudgetScale.min),
                endLabel: l10n.onboardingNoLimit,
              ),
              SizedBox(height: spacing.s4),
              ExcludeSemantics(
                excluding: pieceCap == null,
                child: Opacity(
                  opacity: pieceCap == null ? 0 : 1,
                  child: Text(
                    l10n.onboardingPieceCap(pieceCap ?? 0),
                    style: theme.text.labelMuted,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
        ),
        OnboardingBlock(
          heading: l10n.onboardingStylesHeading,
          trailing: Text(
            l10n.onboardingStylesPicked(state.picked.length),
            style: theme.text.labelMuted,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: spacing.s4,
                children: [
                  for (final tag in state.tags)
                    SewlectChip.selectable(
                      label: tag.name,
                      selected: state.picked.contains(tag.id),
                      onChanged: (picked) =>
                          controller.toggleStyle(tag.id, picked: picked),
                    ),
                ],
              ),
              if (stylesMessage != null) ...[
                SizedBox(height: spacing.s8),
                Semantics(
                  liveRegion: true,
                  child: SewlectNotice(message: stylesMessage.text(l10n)),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
