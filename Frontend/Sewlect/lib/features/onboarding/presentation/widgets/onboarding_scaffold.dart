import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/onboarding/domain/enums/onboarding_step.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class OnboardingScaffold extends StatelessWidget {
  const new({
    required this.step,
    required this.title,
    required this.lead,
    required this.body,
    this.onBack,
    this.footer,
    super.key,
  });

  final OnboardingStep step;
  final String title;
  final String lead;
  final Widget body;
  final VoidCallback? onBack;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final stepLabel = l10n.onboardingStepLabel(
      step.number,
      OnboardingStep.values.length,
    );
    final footer = this.footer;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                spacing.screenGutter,
                spacing.s8,
                spacing.screenGutter,
                0,
              ),
              child: Row(
                children: [
                  if (onBack case final onBack?)
                    SewlectIconButton.plain(
                      icon: SewlectIconName.back,
                      semanticLabel: l10n.onboardingBack,
                      onPressed: onBack,
                    )
                  else
                    SizedBox.square(dimension: theme.press.minTouchTarget),
                  Expanded(
                    child: ExcludeSemantics(
                      child: Text(
                        stepLabel,
                        style: theme.text.labelMuted,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  SizedBox.square(dimension: theme.press.minTouchTarget),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                spacing.screenGutter,
                spacing.s4,
                spacing.screenGutter,
                spacing.s20,
              ),
              child: SewlectStepProgress(
                total: OnboardingStep.values.length,
                completed: step.number,
                semanticLabel: stepLabel,
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  spacing.screenGutter,
                  0,
                  spacing.screenGutter,
                  spacing.s24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(title, style: theme.text.display),
                    ),
                    SizedBox(height: spacing.s8),
                    Text(lead, style: theme.text.bodyMuted),
                    SizedBox(height: spacing.s16),
                    body,
                  ],
                ),
              ),
            ),
            if (footer != null)
              Padding(
                padding: EdgeInsets.fromLTRB(
                  spacing.screenGutter,
                  spacing.s8,
                  spacing.screenGutter,
                  spacing.s16,
                ),
                child: footer,
              ),
          ],
        ),
      ),
    );
  }
}
