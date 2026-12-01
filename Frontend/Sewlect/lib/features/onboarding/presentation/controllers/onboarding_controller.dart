import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/features/onboarding/domain/enums/onboarding_step.dart';
import 'package:sewlect/features/profile/profile.dart';

part 'onboarding_controller.g.dart';

@riverpod
class OnboardingController extends _$OnboardingController {
  @override
  OnboardingStep? build() => switch (ref.watch(currentAccountProvider).value) {
    final account? => OnboardingStep.startFor(account.onboarding),
    null => null,
  };

  Future<void> stepCompleted() =>
      ref.read(currentAccountProvider.notifier).refresh();
}
