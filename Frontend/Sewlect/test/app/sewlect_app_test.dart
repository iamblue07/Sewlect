import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/app/launch/launch_page.dart';
import 'package:sewlect/app/router/app_router.dart';
import 'package:sewlect/app/sewlect_app.dart';
import 'package:sewlect/app/shell/nav_bar_presence.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/error/app_failure_messages.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/core/session/signed_out_reason.dart';
import 'package:sewlect/core/session/token_pair.dart';
import 'package:sewlect/features/auth/auth.dart';
import 'package:sewlect/features/feed/feed.dart';
import 'package:sewlect/features/onboarding/onboarding.dart';
import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect/features/profile/profile.dart';
import 'package:sewlect/features/stylist/stylist.dart';
import 'package:sewlect/features/tryon/tryon.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../helpers/app_test_harness.dart';
import '../helpers/fake_account_repository.dart';
import '../helpers/fake_auth_repository.dart';
import '../helpers/fake_tryon.dart';
import '../helpers/outfit_fixtures.dart';
import '../helpers/test_l10n.dart';

void main() {
  const toastSpec = ToastSpec();
  const settle = Duration(milliseconds: 600);

  late ProviderContainer container;

  Future<void> pumpApp(
    WidgetTester tester, {
    TokenPair? stored,
    FakeAccountRepository? accounts,
    FakeAuthRepository? auth,
    FakeTryonRepository? tryon,
    bool settleAll = true,
  }) async {
    container = await testContainer(
      stored: stored,
      accounts: accounts,
      auth: auth,
      tryon: tryon,
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const SewlectApp(),
      ),
    );
    if (settleAll) {
      await tester.pumpAndSettle();
    }
  }

  String location() =>
      container.read(appRouterProvider).routerDelegate.state.uri.path;

  Future<void> tapTab(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(of: find.byType(GlassNavBar), matching: find.text(label)),
    );
    await tester.pumpAndSettle();
  }

  AuthMode? authMode(WidgetTester tester) =>
      tester.widgetList<AuthPage>(find.byType(AuthPage)).singleOrNull?.mode;

  group('launch routing', () {
    testWidgets('an empty store goes from launch to sign in', (tester) async {
      await pumpApp(tester, settleAll: false);

      expect(find.byType(LaunchPage), findsOneWidget);

      await tester.pumpAndSettle();

      expect(location(), '/sign-in');
      expect(authMode(tester), AuthMode.signIn);
      expect(find.byType(LaunchPage), findsNothing);
    });

    testWidgets('an account needing onboarding goes to onboarding', (
      tester,
    ) async {
      await pumpApp(
        tester,
        stored: storedPair,
        accounts: FakeAccountRepository(
          () async => testAccount(stylesChosen: false),
        ),
      );

      expect(location(), '/onboarding/style');
      expect(find.byType(OnboardingStylePage), findsOneWidget);
    });

    testWidgets('a complete account goes to the feed', (tester) async {
      await pumpApp(tester, stored: storedPair);

      expect(location(), '/feed');
      expect(find.byType(FeedPage), findsOneWidget);
    });

    testWidgets('an account load failure shows the retry, which continues', (
      tester,
    ) async {
      final accounts = FakeAccountRepository(
        () async => throw const AppFailure.network(),
      );
      await pumpApp(tester, stored: storedPair, accounts: accounts);

      expect(location(), '/launch');
      expect(
        find.text(const AppFailure.network().userMessage(testL10n)),
        findsOneWidget,
      );

      accounts.answer = null;
      await tester.tap(find.text(testL10n.launchRetry));
      await tester.pumpAndSettle();

      expect(location(), '/feed');
    });

    testWidgets('signing in goes through launch to the feed', (tester) async {
      await pumpApp(tester);

      await tester.enterText(
        find.byType(TextField).first,
        'daniel@sewlect.app',
      );
      await tester.enterText(find.byType(TextField).last, 'pass1234');
      await tester.tap(find.text(testL10n.authSignIn));
      await tester.pumpAndSettle();

      expect(location(), '/feed');
    });

    testWidgets('the mode link switches between the auth routes', (
      tester,
    ) async {
      await pumpApp(tester);

      await tester.tap(find.text(testL10n.authToCreateAccount));
      await tester.pumpAndSettle();

      expect(location(), '/create-account');
      expect(authMode(tester), AuthMode.createAccount);

      await tester.tap(find.text(testL10n.authToSignIn));
      await tester.pumpAndSettle();

      expect(location(), '/sign-in');
    });
  });

  group('session end', () {
    testWidgets('expiry on a tab goes to sign in with a toast', (tester) async {
      await pumpApp(tester, stored: storedPair);
      await tapTab(tester, testL10n.navSaved);

      await container
          .read(sessionControllerProvider.notifier)
          .end(reason: SignedOutReason.expired);
      await tester.pumpAndSettle();

      expect(location(), '/sign-in');
      expect(find.text(testL10n.sessionExpiredToast), findsOneWidget);
      // No yellow "missing style" underline on text outside a page.
      expect(
        DefaultTextStyle.of(
          tester.element(find.text(testL10n.sessionExpiredToast)),
        ).style.decoration,
        isNot(TextDecoration.underline),
      );

      await tester.pump(toastSpec.infoDisplay + settle);
      await tester.pumpAndSettle();
      expect(find.text(testL10n.sessionExpiredToast), findsNothing);
    });

    testWidgets('signing out on purpose shows no toast', (tester) async {
      await pumpApp(tester, stored: storedPair);

      await container
          .read(sessionControllerProvider.notifier)
          .end(reason: SignedOutReason.signedOutByUser);
      await tester.pumpAndSettle();

      expect(location(), '/sign-in');
      expect(find.text(testL10n.sessionExpiredToast), findsNothing);
    });

    testWidgets('a deleted account goes to sign in with its own toast', (
      tester,
    ) async {
      await pumpApp(tester, stored: storedPair);

      await container
          .read(sessionControllerProvider.notifier)
          .end(reason: SignedOutReason.accountDeleted);
      await tester.pumpAndSettle();

      expect(location(), '/sign-in');
      expect(find.text(testL10n.accountDeletedToast), findsOneWidget);

      await tester.pump(toastSpec.infoDisplay + settle);
      await tester.pumpAndSettle();
    });
  });

  group('profile routes', () {
    FakeTryonRepository withHistory() =>
        FakeTryonRepository()
          ..historyHandler = (_) async =>
              testTryonPage([testTryonSummary('r0'), testTryonSummary('r1')]);

    Future<void> openProfile(WidgetTester tester) async {
      await pumpApp(tester, stored: storedPair, tryon: withHistory());
      await tapTab(tester, testL10n.navProfile);
    }

    Future<void> advance(WidgetTester tester) async {
      for (var pass = 0; pass < 5; pass++) {
        await tester.pump(settle);
      }
    }

    Future<void> reveal(WidgetTester tester, Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    testWidgets('see all opens the try-on grid', (tester) async {
      await openProfile(tester);

      await reveal(tester, find.text(testL10n.tryonSeeAll));

      expect(location(), '/profile/try-ons');
      expect(find.byType(TryonHistoryPage), findsOneWidget);
    });

    testWidgets('a try-on opens the viewer, which opens its outfit', (
      tester,
    ) async {
      await openProfile(tester);

      await reveal(tester, find.byType(SewlectImageTile).first);

      expect(location(), '/profile/try-ons/r0');
      expect(find.byType(TryonViewerPage), findsOneWidget);
      expect(container.read(navBarPresenceProvider), isFalse);

      await tester.tap(find.text(testL10n.tryonViewOutfit));
      await advance(tester);

      expect(location(), '/o/o1');
      expect(find.byType(OutfitOverviewPage), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('the stylist chats row opens the chat history', (tester) async {
      await openProfile(tester);

      await reveal(tester, find.text(testL10n.profileStylistChats));

      expect(location(), '/stylist/history');
      expect(find.byType(StylistHistoryPage), findsOneWidget);
    });

    testWidgets('settings opens change password and comes back', (
      tester,
    ) async {
      await openProfile(tester);

      await tester.tap(find.bySemanticsLabel(testL10n.profileSettings));
      await tester.pumpAndSettle();
      expect(location(), '/profile/settings');

      await tester.tap(find.text(testL10n.settingsChangePassword));
      await tester.pumpAndSettle();
      expect(location(), '/profile/settings/password');

      await tester.tap(find.bySemanticsLabel(testL10n.settingsBack));
      await tester.pumpAndSettle();
      expect(location(), '/profile/settings');
    });

    testWidgets('a details row opens its edit page', (tester) async {
      await openProfile(tester);

      await reveal(tester, find.text(testL10n.profileMeasurementsTitle));

      expect(location(), '/profile/edit/measurements');
      expect(find.byType(ProfileEditPage), findsOneWidget);
    });

    testWidgets('the Profile tab leaves an unchanged edit page at once', (
      tester,
    ) async {
      await openProfile(tester);
      await reveal(tester, find.text(testL10n.profileMeasurementsTitle));

      await tapTab(tester, testL10n.navProfile);

      expect(location(), '/profile');
      expect(find.text(testL10n.profileDiscardTitle), findsNothing);
    });

    testWidgets('the Profile tab asks before discarding edits', (tester) async {
      await openProfile(tester);
      await reveal(tester, find.text(testL10n.profileMeasurementsTitle));
      await tester.enterText(find.byType(TextField).first, '170');
      await tester.pumpAndSettle();

      await tapTab(tester, testL10n.navProfile);
      expect(find.text(testL10n.profileDiscardTitle), findsOneWidget);

      await tester.tap(find.text(testL10n.profileKeepEditing));
      await tester.pumpAndSettle();
      expect(location(), '/profile/edit/measurements');
      expect(find.text('170'), findsOneWidget);

      await tapTab(tester, testL10n.navProfile);
      await tester.tap(find.text(testL10n.profileDiscard));
      await tester.pumpAndSettle();
      expect(location(), '/profile');
    });

    testWidgets('another tab keeps the unsaved edits', (tester) async {
      await openProfile(tester);
      await reveal(tester, find.text(testL10n.profileMeasurementsTitle));
      await tester.enterText(find.byType(TextField).first, '170');
      await tester.pumpAndSettle();

      await tapTab(tester, testL10n.navSaved);
      await tapTab(tester, testL10n.navProfile);

      expect(location(), '/profile/edit/measurements');
      expect(find.text('170'), findsOneWidget);
      expect(find.text(testL10n.profileDiscardTitle), findsNothing);
    });
  });

  group('shell', () {
    final tabs = {
      testL10n.navFeed: FeedPage,
      testL10n.navStylist: StylistPage,
      testL10n.navSaved: SavedPage,
      testL10n.navProfile: ProfilePage,
    };

    testWidgets('tapping each tab shows its page', (tester) async {
      await pumpApp(tester, stored: storedPair);

      for (final MapEntry(key: label, value: page) in tabs.entries) {
        await tapTab(tester, label);

        expect(find.byType(page), findsOneWidget, reason: label);
        for (final other in tabs.values.where((type) => type != page)) {
          expect(find.byType(other), findsNothing, reason: label);
        }
      }
    });

    testWidgets('returning to a tab keeps its state', (tester) async {
      await pumpApp(tester, stored: storedPair);
      final feedElement = tester.element(find.byType(FeedPage));

      await tapTab(tester, testL10n.navStylist);
      final stylistElement = tester.element(find.byType(StylistPage));

      expect(find.byType(FeedPage), findsNothing);
      expect(
        tester.element(find.byType(FeedPage, skipOffstage: false)),
        same(feedElement),
      );

      await tapTab(tester, testL10n.navFeed);

      expect(tester.element(find.byType(FeedPage)), same(feedElement));

      await tapTab(tester, testL10n.navStylist);

      expect(tester.element(find.byType(StylistPage)), same(stylistElement));
    });

    testWidgets('the nav bar is present only while the shell is on top', (
      tester,
    ) async {
      await pumpApp(tester, stored: storedPair);
      expect(container.read(navBarPresenceProvider), isTrue);

      final router = container.read(appRouterProvider);
      unawaited(router.push('/o/o1', extra: testOutfit('o1')));
      await tester.pumpAndSettle();

      expect(location(), '/o/o1');
      expect(container.read(navBarPresenceProvider), isFalse);

      router.pop();
      await tester.pumpAndSettle();

      expect(container.read(navBarPresenceProvider), isTrue);
    });

    testWidgets('an edit behind Adjust shows on the overview after back', (
      tester,
    ) async {
      Future<void> advance() async {
        for (var pass = 0; pass < 5; pass++) {
          await tester.pump(settle);
        }
      }

      await pumpApp(tester, stored: storedPair);
      final router = container.read(appRouterProvider);
      unawaited(router.push('/o/o1', extra: testOutfit('o1')));
      await advance();

      await tester.tap(find.text(testL10n.tryonAdjust));
      await advance();

      expect(location(), '/o/o1/adjust');
      expect(find.byType(OutfitPage), findsOneWidget);

      container
          .read(outfitReplacementsProvider.notifier)
          .replace('o1', testOutfit('o2', totalPrice: 321));
      router.pop();
      await advance();

      expect(location(), '/o/o1');
      expect(find.byType(OutfitOverviewPage), findsOneWidget);
      expect(
        tester.widget<HorizontalHangTag>(find.byType(HorizontalHangTag)).price,
        321,
      );

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('pages get the nav footprint as bottom padding', (
      tester,
    ) async {
      await pumpApp(tester, stored: storedPair);
      final shellContext = tester.element(find.byType(GlassNavBar));
      final pageContext = tester.element(find.byType(FeedPage));

      expect(
        MediaQuery.paddingOf(pageContext).bottom,
        MediaQuery.paddingOf(shellContext).bottom +
            GlassNavBar.footprintOf(shellContext),
      );
    });
  });
}
