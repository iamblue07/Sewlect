import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/features/onboarding/presentation/controllers/style_step_controller.dart';
import 'package:sewlect/features/onboarding/presentation/state/onboarding_message.dart';
import 'package:sewlect/features/profile/profile.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_profile_repository.dart';

void main() {
  late FakeProfileRepository profile;
  late ProviderContainer container;

  setUp(() async {
    profile = FakeProfileRepository();
    container = await testContainer(profile: profile)
      ..listen(styleStepControllerProvider, (_, _) {});
    await container.read(styleStepControllerProvider.future);
  });

  StyleStepController controller() =>
      container.read(styleStepControllerProvider.notifier);

  List<Object> writes() =>
      profile.calls.where((call) => call is! String).toList();

  test('starts on no limit and hides the piece cap', () {
    final state = container.read(styleStepControllerProvider).requireValue;

    expect(state.budgetIndex, BudgetScale.noLimitIndex);
    expect(state.budget, isNull);
    expect(state.pieceCap, isNull);
  });

  test('a budget stop shows its piece cap', () {
    controller().changeBudget(BudgetScale.indexOf(150));
    final state = container.read(styleStepControllerProvider).requireValue;

    expect(state.budget, 150);
    expect(state.pieceCap, 165);
  });

  test('at least one style is required', () async {
    await controller().submit();

    expect(writes(), isEmpty);
    expect(
      container.read(styleStepControllerProvider).requireValue.stylesMessage,
      const OnboardingMessage.stylesRequired(),
    );
  });

  test('no limit saves only the styles', () async {
    controller().toggleStyle('tag-preppy', picked: true);

    await controller().submit();

    expect(writes(), [
      ['tag-preppy'],
    ]);
  });

  test(
    'saving the styles and the budget restarts no feed and says nothing',
    () async {
      container
        ..listen(feedRestartsProvider, (_, _) {})
        ..listen(toastControllerProvider, (_, _) {});
      controller()
        ..toggleStyle('tag-preppy', picked: true)
        ..changeBudget(BudgetScale.indexOf(200));

      await controller().submit();

      expect(writes(), hasLength(2));
      expect(container.read(feedRestartsProvider), 0);
      expect(container.read(toastControllerProvider), isEmpty);
    },
  );

  test('a failed budget save retries both calls', () async {
    controller()
      ..toggleStyle('tag-vintage', picked: true)
      ..changeBudget(BudgetScale.indexOf(200));
    profile.failWith = (call) =>
        call is ProfileChanges ? const AppFailure.network() : null;

    await controller().submit();

    expect(
      container.read(styleStepControllerProvider).requireValue.submitting,
      isFalse,
    );

    profile.failWith = null;
    await controller().submit();

    const budget = ProfileChanges(
      averageBudgetPerOutfit: 200,
      currency: BudgetScale.currency,
    );
    expect(writes(), [
      ['tag-vintage'],
      budget,
      ['tag-vintage'],
      budget,
    ]);
  });
}
