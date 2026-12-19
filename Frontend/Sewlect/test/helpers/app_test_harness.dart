import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/app/feedback/toast_host.dart';
import 'package:sewlect/core/config/app_environment.dart';
import 'package:sewlect/core/config/app_environment_provider.dart';
import 'package:sewlect/core/images/product_image_factory.dart';
import 'package:sewlect/core/platform/app_version.dart';
import 'package:sewlect/core/polling/app_foreground_provider.dart';
import 'package:sewlect/core/session/token_pair.dart';
import 'package:sewlect/core/session/token_store.dart';
import 'package:sewlect/core/session/token_store_provider.dart';
import 'package:sewlect/core/share/share_sheet_provider.dart';
import 'package:sewlect/features/admin/data/repositories/admin_repository_providers.dart';
import 'package:sewlect/features/auth/auth.dart';
import 'package:sewlect/features/feed/feed.dart';
import 'package:sewlect/features/feed/presentation/controllers/feed_clock.dart';
import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect/features/profile/data/repositories/account_repository_provider.dart';
import 'package:sewlect/features/profile/presentation/controllers/profile_image_factory.dart';
import 'package:sewlect/features/profile/profile.dart';
import 'package:sewlect/features/social/social.dart';
import 'package:sewlect/features/stylist/stylist.dart';
import 'package:sewlect/features/tryon/tryon.dart';
import 'package:sewlect/l10n/app_localizations.dart';
import 'package:sewlect_ui/sewlect_ui.dart';
import 'package:sewlect_ui/testing.dart';
import 'package:visibility_detector/visibility_detector.dart';

import 'fake_account_repository.dart';
import 'fake_account_security_repository.dart';
import 'fake_admin.dart';
import 'fake_admin_users.dart';
import 'fake_auth_repository.dart';
import 'fake_avatar.dart';
import 'fake_feed_repository.dart';
import 'fake_feed_search_repository.dart';
import 'fake_interaction_repository.dart';
import 'fake_outfit_repository.dart';
import 'fake_photo_picker.dart';
import 'fake_profile_repository.dart';
import 'fake_saved_outfits_repository.dart';
import 'fake_share_sheet.dart';
import 'fake_stylist_repository.dart';
import 'fake_tryon.dart';

const goldenTag = 'golden';
const phoneSize = Size(390, 844);
const goldenPixelRatio = 2.0;

Color swatchColorFor(String productId) => const [
  Color(0xFFC9DBFF),
  Color(0xFF6FD3FF),
  Color(0xFFEEF4FF),
  Color(0xFF7FA6FF),
  Color(0xFF9DB8E8),
][productId.codeUnits.fold<int>(0, (sum, unit) => sum + unit) % 5];

final storedPair = TokenPair(
  accessToken: 'access',
  refreshToken: 'refresh',
  accessExpiresAt: DateTime.utc(2030),
);

Future<ProviderContainer> testContainer({
  TokenPair? stored,
  FakeAccountRepository? accounts,
  FakeAuthRepository? auth,
  FakeProfileRepository? profile,
  FakeBodyPhotoRepository? photos,
  FakeFeedRepository? feed,
  FakeFeedSearchRepository? feedSearch,
  FakeInteractionRepository? interactions,
  FakeOutfitRepository? outfits,
  FakeSavedOutfitsRepository? saved,
  FakeShareSheet? share,
  ProductImageFactory? imageFactory,
  FakeTryonRepository? tryon,
  FakeTryonImageRepository? tryonImages,
  FakePhotoGallery? gallery,
  FakeStylistRepository? stylist,
  ValueListenable<bool>? foreground,
  FakeAccountSecurityRepository? security,
  FakePhotoPicker? picker,
  FakeAvatarRepository? avatars,
  FakeAvatarCropper? avatarCropper,
  FakeAdminOverviewRepository? adminOverview,
  FakeAdminJobsRepository? adminJobs,
  FakeAdminModelsRepository? adminModels,
  FakeAdminAuditRepository? adminAudit,
  FakeAdminUsersRepository? adminUsers,
  FakeAdminWearFactsRepository? adminWearFacts,
  DateTime Function()? feedNow,
}) async {
  FlutterSecureStorage.setMockInitialValues({});
  final store = TokenStore(const FlutterSecureStorage());
  if (stored != null) {
    await store.write(stored);
  }
  final container = ProviderContainer(
    overrides: [
      appEnvironmentProvider.overrideWithValue(
        AppEnvironment(
          name: 'test',
          apiOrigin: Uri.parse('http://api.test'),
          shareBaseUrl: Uri.parse('https://share.test'),
        ),
      ),
      savedOutfitsRepositoryProvider.overrideWithValue(
        saved ?? FakeSavedOutfitsRepository(),
      ),
      shareSheetProvider.overrideWithValue(share ?? FakeShareSheet()),
      tokenStoreProvider.overrideWithValue(store),
      tryonRepositoryProvider.overrideWithValue(tryon ?? FakeTryonRepository()),
      tryonImageRepositoryProvider.overrideWithValue(
        tryonImages ?? FakeTryonImageRepository(),
      ),
      photoGalleryProvider.overrideWithValue(gallery ?? FakePhotoGallery()),
      tryonImageFactoryProvider.overrideWithValue(
        (url) => SwatchImage(
          color: url == testResultUrl
              ? const Color(0xFF7FA6FF)
              : const Color(0xFF6FD3FF),
        ),
      ),
      appForegroundProvider.overrideWithValue(
        foreground ?? ValueNotifier(true),
      ),
      stylistRepositoryProvider.overrideWithValue(
        stylist ?? FakeStylistRepository(),
      ),
      accountRepositoryProvider.overrideWithValue(
        accounts ?? FakeAccountRepository(),
      ),
      authRepositoryProvider.overrideWithValue(auth ?? FakeAuthRepository()),
      accountSecurityRepositoryProvider.overrideWithValue(
        security ?? FakeAccountSecurityRepository(),
      ),
      photoPickerProvider.overrideWithValue(picker ?? FakePhotoPicker()),
      appVersionProvider.overrideWith((ref) => '1.0.0'),
      profileImageFactoryProvider.overrideWithValue(
        (url) => const SwatchImage(color: Color(0xFFC9DBFF)),
      ),
      avatarImageFactoryProvider.overrideWithValue(
        (avatar, userId) => const SwatchImage(color: Color(0xFF9DB8E8)),
      ),
      avatarRepositoryProvider.overrideWithValue(
        avatars ?? FakeAvatarRepository(),
      ),
      avatarCropperProvider.overrideWithValue(
        avatarCropper ?? FakeAvatarCropper(),
      ),
      adminOverviewRepositoryProvider.overrideWithValue(
        adminOverview ?? FakeAdminOverviewRepository(),
      ),
      adminJobsRepositoryProvider.overrideWithValue(
        adminJobs ?? FakeAdminJobsRepository(),
      ),
      adminModelsRepositoryProvider.overrideWithValue(
        adminModels ?? FakeAdminModelsRepository(),
      ),
      adminAuditRepositoryProvider.overrideWithValue(
        adminAudit ?? FakeAdminAuditRepository(),
      ),
      adminUsersRepositoryProvider.overrideWithValue(
        adminUsers ?? FakeAdminUsersRepository(),
      ),
      adminWearFactsRepositoryProvider.overrideWithValue(
        adminWearFacts ?? FakeAdminWearFactsRepository(),
      ),
      profileRepositoryProvider.overrideWithValue(
        profile ?? FakeProfileRepository(),
      ),
      bodyPhotoRepositoryProvider.overrideWithValue(
        photos ?? FakeBodyPhotoRepository(),
      ),
      feedRepositoryProvider.overrideWithValue(
        feed ?? FakeFeedRepository.paged(const [[]]),
      ),
      if (feedNow != null) feedClockProvider.overrideWithValue(feedNow),
      feedSearchRepositoryProvider.overrideWithValue(
        feedSearch ?? FakeFeedSearchRepository(),
      ),
      interactionRepositoryProvider.overrideWithValue(
        interactions ?? FakeInteractionRepository(),
      ),
      outfitRepositoryProvider.overrideWithValue(
        outfits ?? FakeOutfitRepository(),
      ),
      productImageFactoryProvider.overrideWithValue(
        imageFactory ??
            (url, productId) => SwatchImage(color: swatchColorFor(productId)),
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Widget pageHarness(
  ProviderContainer container,
  Widget page, {
  bool disableAnimations = false,

  /// Wraps the shell in a transparent Material, as the app does, so a toast
  /// has a text style. Off by default so the older goldens stay as they are.
  bool appShell = false,
}) {
  VisibilityDetectorController.instance.updateInterval = Duration.zero;
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [AppLocalizations.delegate],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildSewlectThemeData(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(disableAnimations: disableAnimations),
        child: appShell
            ? Material(
                type: MaterialType.transparency,
                child: LightField(
                  child: BackdropGroup(child: ToastHost(child: child!)),
                ),
              )
            : LightField(
                child: BackdropGroup(child: ToastHost(child: child!)),
              ),
      ),
      home: page,
    ),
  );
}

void usePhoneView(WidgetTester tester) {
  tester.view
    ..physicalSize = phoneSize * goldenPixelRatio
    ..devicePixelRatio = goldenPixelRatio;
  addTearDown(tester.view.reset);
}

Future<void> settleAssets(WidgetTester tester, {bool animating = false}) async {
  for (var pass = 0; pass < 3; pass++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    if (animating) {
      await tester.pump();
    } else {
      await tester.pumpAndSettle();
    }
  }
}

Future<void> expectScreenGolden(String name) => expectLater(
  find.byType(LightField),
  matchesGoldenFile('goldens/$name.png'),
);
