import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/features/profile/profile.dart';
import 'package:sewlect/features/tryon/tryon.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_account_repository.dart';
import '../../../../helpers/fake_photo_picker.dart';
import '../../../../helpers/fake_profile_repository.dart';
import '../../../../helpers/fake_tryon.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  const tall = Size(390, 1500);

  final complete = UserProfile(
    styleTags: testStyleTags.take(5).toList(),
    displayName: 'Jane',
    birthDate: DateTime(1995, 5, 5),
    sex: Sex.female,
    heightCm: 168,
    weightKg: 62,
    footLengthCm: 25.5,
    averageBudgetPerOutfit: 150,
    currency: 'EUR',
  );
  final bothPhotos = [
    BodyPhoto(
      type: PhotoType.front,
      downloadUrl: Uri.parse('https://r2.test/front'),
    ),
    BodyPhoto(
      type: PhotoType.back,
      downloadUrl: Uri.parse('https://r2.test/back'),
    ),
  ];

  late ProviderContainer container;
  late FakeBodyPhotoRepository photos;
  late FakePhotoPicker picker;
  late List<Object> events;

  Future<void> pumpPage(
    WidgetTester tester, {
    UserProfile? profile,
    List<BodyPhoto>? stored,
    List<TryonSummary>? tryons,
    AppFailure? photoFailure,
    Size size = phoneSize,
  }) async {
    tester.view
      ..physicalSize = size * goldenPixelRatio
      ..devicePixelRatio = goldenPixelRatio;
    addTearDown(tester.view.reset);
    events = [];
    photos = FakeBodyPhotoRepository()
      ..stored = stored ?? bothPhotos
      ..listFailure = photoFailure;
    picker = FakePhotoPicker();
    final history =
        tryons ??
        [
          for (final (index, id) in ['a', 'b', 'c', 'd'].indexed)
            testTryonSummary(
              id,
              completedAt: DateTime(2026, 11, 12 - index, 10),
            ),
        ];
    container = await testContainer(
      profile: FakeProfileRepository(profile: profile ?? complete),
      accounts: FakeAccountRepository(),
      photos: photos,
      picker: picker,
      tryon: FakeTryonRepository()
        ..historyHandler = (_) async => testTryonPage(history),
    );
    await tester.runAsync(
      () => container
          .read(sessionControllerProvider.notifier)
          .establish(storedPair),
    );
    await tester.pumpWidget(
      pageHarness(
        container,
        Material(
          type: MaterialType.transparency,
          child: ProfilePage(
            selected: true,
            tryons: TryonHistoryStrip(
              selected: true,
              onSeeAll: () => events.add('seeAll'),
              onOpen: events.add,
              onBrowseFeed: () => events.add('feed'),
            ),
            onOpenStylistChats: () => events.add('chats'),
            onOpenSettings: () => events.add('settings'),
            onEdit: events.add,
          ),
        ),
        disableAnimations: true,
      ),
    );
    await settleAssets(tester);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('shows who you are and what is stored', (tester) async {
    await pumpPage(tester, size: tall);

    expect(find.text('Jane'), findsOneWidget);
    expect(find.text('daniel@sewlect.app'), findsOneWidget);
    expect(
      find.text(testL10n.profileMemberSince('November 2026')),
      findsOneWidget,
    );
    expect(find.text('Jane · 5 May 1995'), findsOneWidget);
    expect(find.text('168 cm · 62 kg · 25.5 cm foot'), findsOneWidget);
    expect(find.text(testL10n.onboardingEuroAmount(150)), findsOneWidget);
    expect(find.text('minimalist · streetwear · preppy · +2'), findsOneWidget);
    expect(find.text(testL10n.tryonHistoryCount(4)), findsOneWidget);
    expect(find.byType(SewlectImageTile), findsAtLeastNWidgets(3));
  });

  testWidgets('the links call back', (tester) async {
    await pumpPage(tester, size: tall);

    await tap(tester, find.bySemanticsLabel(testL10n.profileSettings));
    await tap(tester, find.text(testL10n.profileMeasurementsTitle));
    await tap(tester, find.text(testL10n.profileBudgetTitle));
    await tap(tester, find.text(testL10n.profileStylesTitle));
    await tap(tester, find.text(testL10n.tryonSeeAll));
    await tap(tester, find.text(testL10n.profileStylistChats));

    expect(events, [
      'settings',
      ProfileSection.measurements,
      ProfileSection.budget,
      ProfileSection.styles,
      'seeAll',
      'chats',
    ]);
  });

  testWidgets('the catalog explains why it is locked', (tester) async {
    await pumpPage(tester, size: tall);
    expect(find.text(testL10n.profileCatalogNote), findsNothing);

    await tap(tester, find.text(testL10n.onboardingCatalogHeading));

    expect(find.text(testL10n.profileCatalogNote), findsOneWidget);
    expect(events, isEmpty);
  });

  testWidgets('a new user is offered a name and a try-on', (tester) async {
    await pumpPage(
      tester,
      profile: const UserProfile(styleTags: [], sex: Sex.female),
      stored: [bothPhotos.first],
      tryons: const [],
      size: tall,
    );

    expect(find.text(testL10n.profileAddBack), findsOneWidget);
    expect(find.text(testL10n.profileNotSet), findsNWidgets(3));
    expect(find.text(testL10n.onboardingNoLimit), findsOneWidget);
    await tap(tester, find.text(testL10n.profileAddName));
    await tap(tester, find.text(testL10n.tryonHistoryBrowse));

    expect(events, [ProfileSection.details, 'feed']);
  });

  testWidgets('the add name link lines up with the email', (tester) async {
    await pumpPage(
      tester,
      profile: const UserProfile(styleTags: [], sex: Sex.female),
      size: tall,
    );

    expect(
      tester.getTopLeft(find.text(testL10n.profileAddName)).dx,
      tester.getTopLeft(find.text('daniel@sewlect.app')).dx,
    );
  });

  testWidgets('one failed section leaves the others', (tester) async {
    await pumpPage(
      tester,
      photoFailure: const AppFailure.network(),
      size: tall,
    );

    expect(find.byType(SewlectErrorState), findsOneWidget);
    expect(find.text('Jane'), findsOneWidget);
    expect(find.byType(SewlectImageTile), findsAtLeastNWidgets(3));

    photos.listFailure = null;
    await tap(tester, find.text(testL10n.failureRetry));

    expect(find.byType(SewlectPhotoSlot), findsNWidgets(2));
  });

  testWidgets('replacing the front photo warns first', (tester) async {
    await pumpPage(tester, size: tall);

    await tap(tester, find.text(testL10n.profileFrontSlot));

    expect(find.text(testL10n.profileFrontWarning), findsOneWidget);
    expect(find.text(testL10n.onboardingTakePhoto), findsNothing);

    await tap(tester, find.text(testL10n.profileReplace));
    expect(find.byType(ModelRail), findsOneWidget);
    await tap(tester, find.text(testL10n.onboardingChooseFromGallery));

    expect(picker.picks, [PhotoSource.gallery]);
    expect(photos.uploads.single.$1, PhotoType.front);
  });

  testWidgets('cancelling the warning changes nothing', (tester) async {
    await pumpPage(tester, size: tall);
    await tap(tester, find.text(testL10n.profileFrontSlot));

    await tap(tester, find.text(testL10n.profileCancel));

    expect(find.text(testL10n.profileFrontWarning), findsNothing);
    expect(photos.uploads, isEmpty);
  });

  testWidgets('the back photo has no warning and no models', (tester) async {
    await pumpPage(tester, size: tall);

    await tap(tester, find.text(testL10n.profileBackSlot));

    expect(find.text(testL10n.profileFrontWarning), findsNothing);
    expect(find.text(testL10n.onboardingTakePhoto), findsOneWidget);
    expect(find.byType(ModelRail), findsNothing);
  });

  testWidgets('golden: complete', tags: goldenTag, (tester) async {
    await pumpPage(tester, size: tall);

    await expectScreenGolden('profile_complete');
  });

  testWidgets('golden: new user', tags: goldenTag, (tester) async {
    await pumpPage(
      tester,
      profile: const UserProfile(styleTags: [], sex: Sex.female),
      stored: [bothPhotos.first],
      tryons: const [],
      size: tall,
    );

    await expectScreenGolden('profile_new_user');
  });

  testWidgets('golden: one section failed', tags: goldenTag, (tester) async {
    await pumpPage(
      tester,
      photoFailure: const AppFailure.network(),
      size: tall,
    );

    await expectScreenGolden('profile_section_failed');
  });

  testWidgets('golden: front warning', tags: goldenTag, (tester) async {
    await pumpPage(tester);
    await tap(tester, find.text(testL10n.profileFrontSlot));

    await expectScreenGolden('profile_front_warning');
  });
}
