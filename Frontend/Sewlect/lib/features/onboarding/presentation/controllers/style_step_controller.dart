import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';
import 'package:sewlect/features/onboarding/presentation/controllers/onboarding_controller.dart';
import 'package:sewlect/features/onboarding/presentation/state/style_step_state.dart';
import 'package:sewlect/features/profile/profile.dart';

part 'style_step_controller.g.dart';

@Riverpod(retry: noAutomaticRetry)
class StyleStepController extends _$StyleStepController {
  @override
  Future<StyleStepState> build() async => StyleStepState(
    tags: await ref.watch(profileRepositoryProvider).getStyleTags(),
  );

  void _update(StyleStepState Function(StyleStepState) change) {
    if (state.value case final current?) {
      state = AsyncData(change(current));
    }
  }

  void toggleStyle(String tagId, {required bool picked}) => _update(
    (current) => current.copyWith(
      picked: {
        for (final id in current.picked)
          if (id != tagId) id,
        if (picked) tagId,
      },
    ),
  );

  void changeBudget(int index) =>
      _update((current) => current.copyWith(budgetIndex: index));

  Future<void> submit() async {
    final current = state.value;
    if (current == null || current.submitting) {
      return;
    }
    _update((current) => current.copyWith(submitted: true));
    if (current.picked.isEmpty) {
      return;
    }
    _update((current) => current.copyWith(submitting: true));
    final repository = ref.read(profileRepositoryProvider);
    try {
      await repository.replaceStylePreferences(current.picked.toList());
      if (current.budget case final budget?) {
        await repository.updateProfile(
          ProfileChanges(
            averageBudgetPerOutfit: budget.toDouble(),
            currency: BudgetScale.currency,
          ),
        );
      }
      if (!ref.mounted) {
        return;
      }
      ref.invalidate(currentProfileProvider);
      await ref.read(onboardingControllerProvider.notifier).stepCompleted();
      if (ref.mounted) {
        _update((current) => current.copyWith(submitting: false));
      }
    } on AppFailure catch (failure) {
      if (!ref.mounted) {
        return;
      }
      _update((current) => current.copyWith(submitting: false));
      ref.read(toastControllerProvider.notifier).showFailure(failure);
    }
  }
}
