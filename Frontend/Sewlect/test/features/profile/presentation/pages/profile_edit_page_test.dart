import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/error/app_failure_messages.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/features/profile/presentation/controllers/profile_edit_controller.dart';
import 'package:sewlect/features/profile/presentation/state/profile_draft.dart';
import 'package:sewlect/features/profile/profile.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_profile_repository.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  final stored = UserProfile(
    styleTags: [testStyleTags.first, testStyleTags[3]],
    displayName: 'Jane',
    birthDate: DateTime(1995, 5, 5),
    heightCm: 168,
    weightKg: 62,
    footLengthCm: 25.5,
  );

  late FakeProfileRepository repository;
  late ProviderContainer container;
  late int done;

  Future<void> pumpPage(
    WidgetTester tester,
    ProfileSection section, {
    UserProfile? profile,
    bool appShell = false,
  }) async {
    usePhoneView(tester);
    done = 0;
    repository = FakeProfileRepository(
      profile: profile ?? stored,
      appliesAllChanges: true,
    );
    container = await testContainer(profile: repository);
    await tester.runAsync(
      () => container
          .read(sessionControllerProvider.notifier)
          .establish(storedPair),
    );
    await tester.pumpWidget(
      pageHarness(
        container,
        Scaffold(
          backgroundColor: Colors.transparent,
          body: ProfileEditPage(section: section, onDone: () => done++),
        ),
        disableAnimations: true,
        appShell: appShell,
      ),
    );
    await settleAssets(tester);
  }

  SewlectButton save(WidgetTester tester) => tester.widget<SewlectButton>(
    find.widgetWithText(SewlectButton, testL10n.profileSave),
  );

  Finder back() => find.bySemanticsLabel(testL10n.profileBack);

  testWidgets('save waits for a change, then saves and leaves', (tester) async {
    await pumpPage(tester, ProfileSection.details);
    expect(save(tester).onPressed, isNull);

    await tester.enterText(find.byType(TextField).first, 'Janet');
    await tester.pump();
    await tester.tap(find.text(testL10n.profileSave));
    await tester.pumpAndSettle();

    expect(repository.calls.last, const ProfileChanges(displayName: 'Janet'));
    expect(done, 1);
  });

  testWidgets('back without edits leaves at once', (tester) async {
    await pumpPage(tester, ProfileSection.measurements);

    await tester.tap(back());
    await tester.pumpAndSettle();

    expect(done, 1);
    expect(find.text(testL10n.profileDiscardTitle), findsNothing);
  });

  testWidgets('back with edits asks before discarding', (tester) async {
    await pumpPage(tester, ProfileSection.measurements);
    await tester.enterText(find.byType(TextField).first, '170');
    await tester.pump();

    await tester.tap(back());
    await tester.pumpAndSettle();
    expect(find.text(testL10n.profileDiscardTitle), findsOneWidget);

    await tester.tap(find.text(testL10n.profileKeepEditing));
    await tester.pumpAndSettle();
    expect(done, 0);

    await tester.tap(back());
    await tester.pumpAndSettle();
    await tester.tap(find.text(testL10n.profileDiscard));
    await tester.pumpAndSettle();

    expect(done, 1);
    expect(repository.calls.whereType<ProfileChanges>(), isEmpty);
  });

  testWidgets('a failure stays on the page as a notice', (tester) async {
    await pumpPage(tester, ProfileSection.details);
    repository.failWith = (call) =>
        call is ProfileChanges ? const AppFailure.network() : null;

    await tester.enterText(find.byType(TextField).first, 'Janet');
    await tester.pump();
    await tester.tap(find.text(testL10n.profileSave));
    await tester.pumpAndSettle();

    expect(done, 0);
    expect(
      find.text(const AppFailure.network().userMessage(testL10n)),
      findsOneWidget,
    );
  });

  testWidgets('removing every style says one is required', (tester) async {
    await pumpPage(tester, ProfileSection.styles);

    await tester.tap(find.text(testStyleTags.first.name));
    await tester.pump();
    await tester.tap(find.text(testStyleTags[3].name));
    await tester.pump();
    await tester.tap(find.text(testL10n.profileSave));
    await tester.pumpAndSettle();

    expect(find.text(testL10n.onboardingStylesRequired), findsOneWidget);
    expect(done, 0);
  });

  testWidgets('golden: a new budget restarts the feed', tags: goldenTag, (
    tester,
  ) async {
    await pumpPage(
      tester,
      ProfileSection.budget,
      profile: stored.copyWith(averageBudgetPerOutfit: 150, currency: 'EUR'),
      appShell: true,
    );
    container
        .read(profileEditControllerProvider(ProfileSection.budget).notifier)
        .change(BudgetDraft(index: BudgetScale.indexOf(200)));
    await tester.pump();

    await tester.tap(find.text(testL10n.profileSave));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text(testL10n.profileBudgetFeedRestarted), findsOneWidget);
    await expectScreenGolden('profile_budget_feed_restarted');
  });

  for (final (section, name) in [
    (ProfileSection.details, 'profile_edit_details'),
    (ProfileSection.measurements, 'profile_edit_measurements'),
    (ProfileSection.budget, 'profile_edit_budget'),
    (ProfileSection.styles, 'profile_edit_styles'),
  ]) {
    testWidgets('golden: $name', tags: goldenTag, (tester) async {
      await pumpPage(tester, section);

      await expectScreenGolden(name);
    });
  }
}
