import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/app/feedback/toast_host.dart';
import 'package:sewlect/core/config/app_environment.dart';
import 'package:sewlect/core/config/app_environment_provider.dart';
import 'package:sewlect/core/session/token_pair.dart';
import 'package:sewlect/core/session/token_store.dart';
import 'package:sewlect/core/session/token_store_provider.dart';
import 'package:sewlect/features/auth/auth.dart';
import 'package:sewlect/features/profile/data/repositories/account_repository_provider.dart';
import 'package:sewlect/features/profile/profile.dart';
import 'package:sewlect/l10n/app_localizations.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import 'fake_account_repository.dart';
import 'fake_auth_repository.dart';
import 'fake_profile_repository.dart';

const goldenTag = 'golden';
const phoneSize = Size(390, 844);
const goldenPixelRatio = 2.0;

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
}) async {
  FlutterSecureStorage.setMockInitialValues({});
  final store = TokenStore(const FlutterSecureStorage());
  if (stored != null) {
    await store.write(stored);
  }
  final container = ProviderContainer(
    overrides: [
      appEnvironmentProvider.overrideWithValue(
        AppEnvironment(name: 'test', apiOrigin: Uri.parse('http://api.test')),
      ),
      tokenStoreProvider.overrideWithValue(store),
      accountRepositoryProvider.overrideWithValue(
        accounts ?? FakeAccountRepository(),
      ),
      authRepositoryProvider.overrideWithValue(auth ?? FakeAuthRepository()),
      profileRepositoryProvider.overrideWithValue(
        profile ?? FakeProfileRepository(),
      ),
      bodyPhotoRepositoryProvider.overrideWithValue(
        photos ?? FakeBodyPhotoRepository(),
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
}) => UncontrolledProviderScope(
  container: container,
  child: MaterialApp(
    debugShowCheckedModeBanner: false,
    localizationsDelegates: const [AppLocalizations.delegate],
    supportedLocales: AppLocalizations.supportedLocales,
    theme: buildSewlectThemeData(),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(disableAnimations: disableAnimations),
      child: LightField(
        child: BackdropGroup(child: ToastHost(child: child!)),
      ),
    ),
    home: page,
  ),
);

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
