import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/features/profile/presentation/controllers/profile_edit_controller.dart';
import 'package:sewlect/features/profile/presentation/state/profile_draft.dart';
import 'package:sewlect/features/profile/presentation/state/profile_edit_state.dart';
import 'package:sewlect/features/profile/profile.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_account_repository.dart';
import '../../../../helpers/fake_profile_repository.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  final stored = UserProfile(
    styleTags: [testStyleTags.first],
    displayName: 'Jane',
    birthDate: DateTime(1995, 5, 5),
    heightCm: 168,
    weightKg: 62,
    averageBudgetPerOutfit: 150,
    currency: 'EUR',
  );

  late FakeProfileRepository repository;
  late FakeAccountRepository accounts;
  late ProviderContainer container;

  Future<ProfileEditController> open(
    ProfileSection section, {
    UserProfile? profile,
  }) async {
    repository = FakeProfileRepository(
      profile: profile ?? stored,
      appliesAllChanges: true,
    );
    accounts = FakeAccountRepository();
    container = await testContainer(profile: repository, accounts: accounts);
    await container
        .read(sessionControllerProvider.notifier)
        .establish(storedPair);
    final provider = profileEditControllerProvider(section);
    container
      ..listen(provider, (_, _) {})
      ..listen(feedRestartsProvider, (_, _) {})
      ..listen(currentAccountProvider, (_, _) {});
    await container.read(provider.future);
    await container.read(currentAccountProvider.future);
    final controller = container.read(provider.notifier);
    return controller;
  }

  ProfileEditState state(ProfileSection section) =>
      container.read(profileEditControllerProvider(section)).requireValue;

  List<ProfileChanges> sent() =>
      repository.calls.whereType<ProfileChanges>().toList();

  int restarts() => container.read(feedRestartsProvider);

  List<String> toasts() => [
    for (final toast in container.read(toastControllerProvider))
      toast.message(testL10n),
  ];

  DetailsDraft details({
    String name = 'Jane',
    String birthDate = '05/05/1995',
  }) => DetailsDraft(name: name, birthDate: birthDate);

  MeasurementsDraft measurements({
    String height = '168',
    String weight = '62',
    String footLength = '',
  }) =>
      MeasurementsDraft(height: height, weight: weight, footLength: footLength);

  group('name and birth date', () {
    test('starts from the stored values, with nothing to save', () async {
      final controller = await open(ProfileSection.details);

      expect(state(ProfileSection.details).draft, details());
      expect(state(ProfileSection.details).changed, isFalse);
      expect(await controller.save(), isFalse);
      expect(sent(), isEmpty);
    });

    test('sends only what changed, then updates and tells', () async {
      final controller = await open(ProfileSection.details);
      final accountCalls = accounts.calls;

      controller.change(details(name: ' Janet '));

      expect(await controller.save(), isTrue);
      expect(sent(), [const ProfileChanges(displayName: 'Janet')]);
      expect(
        container.read(currentProfileProvider).value?.displayName,
        'Janet',
      );
      expect(toasts(), [testL10n.profileSaved]);
      expect(accounts.calls, greaterThan(accountCalls));
      expect(state(ProfileSection.details).changed, isFalse);
    });

    test('clears an emptied birth date that was stored', () async {
      final controller = await open(ProfileSection.details);

      controller.change(details(birthDate: ''));
      await controller.save();

      expect(sent(), [
        const ProfileChanges(clear: {ClearableProfileField.birthDate}),
      ]);
      expect(container.read(currentProfileProvider).value?.birthDate, isNull);
    });

    test('an empty birth date that was never set is no change', () async {
      final controller = await open(
        ProfileSection.details,
        profile: const UserProfile(styleTags: [], displayName: 'Jane'),
      );

      controller.change(details(birthDate: ''));

      expect(state(ProfileSection.details).changed, isFalse);
    });

    test('an emptied name is refused before sending', () async {
      final controller = await open(ProfileSection.details);

      controller.change(details(name: '  '));

      expect(await controller.save(), isFalse);
      expect(state(ProfileSection.details).submitted, isTrue);
      expect(sent(), isEmpty);
    });

    test('an impossible date is refused before sending', () async {
      final controller = await open(ProfileSection.details);

      controller.change(details(birthDate: '31/02/1995'));

      expect(await controller.save(), isFalse);
      expect(sent(), isEmpty);
    });
  });

  group('measurements', () {
    test('writing the same number another way is no change', () async {
      final controller = await open(ProfileSection.measurements);

      controller.change(measurements(height: '168.0'));

      expect(state(ProfileSection.measurements).changed, isFalse);
    });

    test('clears an emptied value and sets a new one', () async {
      final controller = await open(ProfileSection.measurements);

      controller.change(measurements(height: '', footLength: '25,5'));
      await controller.save();

      expect(sent(), [
        const ProfileChanges(
          footLengthCm: 25.5,
          clear: {ClearableProfileField.heightCm},
        ),
      ]);
    });

    test('an unreadable number is refused before sending', () async {
      final controller = await open(ProfileSection.measurements);

      controller.change(measurements(weight: 'abc'));

      expect(await controller.save(), isFalse);
      expect(sent(), isEmpty);
    });
  });

  group('budget', () {
    test('No limit clears a stored budget', () async {
      final controller = await open(ProfileSection.budget);

      controller.change(const BudgetDraft(index: BudgetScale.noLimitIndex));
      await controller.save();

      expect(sent(), [
        const ProfileChanges(
          clear: {ClearableProfileField.averageBudgetPerOutfit},
        ),
      ]);
    });

    test('No limit without a budget is no change', () async {
      final controller = await open(
        ProfileSection.budget,
        profile: const UserProfile(styleTags: []),
      );

      controller.change(const BudgetDraft(index: BudgetScale.noLimitIndex));

      expect(state(ProfileSection.budget).changed, isFalse);
    });

    test('an amount goes out with its currency', () async {
      final controller = await open(ProfileSection.budget);

      controller.change(BudgetDraft(index: BudgetScale.indexOf(200)));
      await controller.save();

      expect(sent(), [
        const ProfileChanges(averageBudgetPerOutfit: 200, currency: 'EUR'),
      ]);
    });

    test('a budget that cleared the feed restarts it and says so', () async {
      final controller = await open(ProfileSection.budget);

      controller.change(BudgetDraft(index: BudgetScale.indexOf(200)));
      await controller.save();

      expect(restarts(), 1);
      expect(toasts(), [testL10n.profileBudgetFeedRestarted]);
    });

    test('a budget saved after the reset budget was spent does not '
        'restart the feed', () async {
      final controller = await open(ProfileSection.budget);
      repository.budgetClearsFeed = false;

      controller.change(BudgetDraft(index: BudgetScale.indexOf(200)));
      expect(await controller.save(), isTrue);

      expect(restarts(), 0);
      expect(toasts(), [testL10n.profileBudgetFeedLater]);
      expect(
        container.read(currentProfileProvider).value?.averageBudgetPerOutfit,
        200,
      );
    });

    test('removing the limit restarts the feed too', () async {
      final controller = await open(ProfileSection.budget);

      controller.change(const BudgetDraft(index: BudgetScale.noLimitIndex));
      await controller.save();

      expect(restarts(), 1);
      expect(toasts(), [testL10n.profileBudgetFeedRestarted]);
    });

    test('a failed budget save restarts nothing', () async {
      final controller = await open(ProfileSection.budget);
      repository.failWith = (call) =>
          call is ProfileChanges ? const AppFailure.network() : null;

      controller.change(BudgetDraft(index: BudgetScale.indexOf(200)));
      await controller.save();

      expect(restarts(), 0);
      expect(toasts(), isEmpty);
    });
  });

  group('other sections never restart the feed', () {
    test('name and birth date', () async {
      final controller = await open(ProfileSection.details);

      controller.change(details(name: 'Janet'));
      await controller.save();

      expect(restarts(), 0);
      expect(toasts(), [testL10n.profileSaved]);
    });

    test('measurements', () async {
      final controller = await open(ProfileSection.measurements);

      controller.change(measurements(height: '170'));
      await controller.save();

      expect(restarts(), 0);
      expect(toasts(), [testL10n.profileSaved]);
    });
  });

  group('styles', () {
    test('loads the tags and replaces the preferences', () async {
      final controller = await open(ProfileSection.styles);

      expect(state(ProfileSection.styles).tags, testStyleTags);

      controller.change(StylesDraft(picked: {testStyleTags[1].id}));
      await controller.save();

      expect(repository.calls.last, [testStyleTags[1].id]);
      expect(container.read(currentProfileProvider).value?.styleTags, [
        testStyleTags[1],
      ]);
    });

    test('a changed set restarts the feed and says so', () async {
      final controller = await open(ProfileSection.styles);

      controller.change(
        StylesDraft(picked: {testStyleTags.first.id, testStyleTags[1].id}),
      );
      await controller.save();

      expect(restarts(), 1);
      expect(toasts(), [testL10n.profileStylesFeedRestarted]);
    });

    test('the same set saved again is a plain save', () async {
      final controller = await open(ProfileSection.styles);

      // Another screen already saved this very set while this one was open.
      container
          .read(currentProfileProvider.notifier)
          .apply(
            stored.copyWith(styleTags: [testStyleTags.first, testStyleTags[1]]),
          );
      controller.change(
        StylesDraft(picked: {testStyleTags.first.id, testStyleTags[1].id}),
      );
      expect(await controller.save(), isTrue);

      expect(restarts(), 0);
      expect(toasts(), [testL10n.profileSaved]);
    });

    test('at least one style is required', () async {
      final controller = await open(ProfileSection.styles);

      controller.change(const StylesDraft(picked: {}));

      expect(await controller.save(), isFalse);
      expect(state(ProfileSection.styles).submitted, isTrue);
      expect(repository.calls.whereType<List<String>>(), isEmpty);
    });
  });

  test('a failed save keeps the edit and the failure', () async {
    final controller = await open(ProfileSection.details);
    repository.failWith = (call) =>
        call is ProfileChanges ? const AppFailure.network() : null;

    controller.change(details(name: 'Janet'));

    expect(await controller.save(), isFalse);
    final failed = state(ProfileSection.details);
    expect(failed.failure, const AppFailure.network());
    expect(failed.saving, isFalse);
    expect(failed.changed, isTrue);
    expect(toasts(), isEmpty);
  });

  test('no change ever sets and clears the same field', () {
    final drafts = <ProfileDraft>[
      for (final date in ['', '05/05/1995', '06/06/1996'])
        details(birthDate: date),
      for (final (height, weight, footLength) in [
        ('', '', ''),
        ('170', '70', '26'),
      ])
        measurements(height: height, weight: weight, footLength: footLength),
      for (final index in [0, BudgetScale.noLimitIndex])
        BudgetDraft(index: index),
    ];

    for (final profile in [stored, const UserProfile(styleTags: [])]) {
      for (final draft in drafts) {
        final changes = draft.changesFrom(profile);
        final set = {
          if (changes.birthDate != null) ClearableProfileField.birthDate,
          if (changes.heightCm != null) ClearableProfileField.heightCm,
          if (changes.weightKg != null) ClearableProfileField.weightKg,
          if (changes.footLengthCm != null) ClearableProfileField.footLengthCm,
          if (changes.averageBudgetPerOutfit != null)
            ClearableProfileField.averageBudgetPerOutfit,
        };

        expect(set.intersection(changes.clear), isEmpty, reason: '$draft');
      }
    }
  });
}
