import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/features/onboarding/onboarding.dart';
import 'package:sewlect/features/onboarding/presentation/controllers/style_step_controller.dart';
import 'package:sewlect/features/profile/profile.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_profile_repository.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  Future<ProviderContainer> pumpProfileStep(
    WidgetTester tester, {
    Sex? sex,
  }) async {
    usePhoneView(tester);
    final container = await testContainer(
      profile: FakeProfileRepository(
        profile: UserProfile(styleTags: const [], sex: sex),
      ),
    );
    await tester.pumpWidget(
      pageHarness(container, OnboardingProfilePage(onContinue: () {})),
    );
    await settleAssets(tester);
    return container;
  }

  group('step 1', () {
    testWidgets('empty, before a catalog is chosen', tags: goldenTag, (
      tester,
    ) async {
      await pumpProfileStep(tester);

      expect(find.text(testL10n.onboardingPhotoNeedsCatalog), findsOneWidget);
      await expectScreenGolden('onboarding_profile_unset');
    });

    testWidgets('a locked catalog shows its model rail', tags: goldenTag, (
      tester,
    ) async {
      await pumpProfileStep(tester, sex: Sex.female);

      expect(
        find.bySemanticsLabel(testL10n.onboardingModelLabel(1, 4)),
        findsOneWidget,
      );
      await expectScreenGolden('onboarding_profile_locked');
    });

    testWidgets('Everything offers all 8 models', (tester) async {
      await pumpProfileStep(tester, sex: Sex.other);

      expect(
        find.bySemanticsLabel(testL10n.onboardingModelLabel(1, 8)),
        findsOneWidget,
      );
    });

    testWidgets('continuing empty flags every missing part', (tester) async {
      await pumpProfileStep(tester);

      await tester.tap(find.text(testL10n.onboardingContinue));
      await settleAssets(tester);

      expect(find.text(testL10n.onboardingNameEmpty), findsOneWidget);
      expect(find.text(testL10n.onboardingCatalogRequired), findsOneWidget);
      expect(find.text(testL10n.onboardingPhotoRequired), findsOneWidget);
    });
  });

  group('step 2', () {
    Future<ProviderContainer> pumpStyleStep(WidgetTester tester) async {
      usePhoneView(tester);
      final container = await testContainer();
      await tester.pumpWidget(
        pageHarness(container, OnboardingStylePage(onBack: () {})),
      );
      await settleAssets(tester);
      return container;
    }

    testWidgets('no limit', tags: goldenTag, (tester) async {
      await pumpStyleStep(tester);

      await expectScreenGolden('onboarding_style_no_limit');
    });

    testWidgets('a budget set', tags: goldenTag, (tester) async {
      final container = await pumpStyleStep(tester);

      container.read(styleStepControllerProvider.notifier)
        ..changeBudget(BudgetScale.indexOf(150))
        ..toggleStyle(testStyleTags.first.id, picked: true)
        ..toggleStyle(testStyleTags[3].id, picked: true);
      await settleAssets(tester);

      expect(find.text(testL10n.onboardingPieceCap(165)), findsOneWidget);
      await expectScreenGolden('onboarding_style_budget');
    });
  });
}
