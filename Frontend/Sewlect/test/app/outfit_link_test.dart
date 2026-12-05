import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/app/router/app_router.dart';
import 'package:sewlect/app/sewlect_app.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/core/session/signed_out_reason.dart';
import 'package:sewlect/core/session/token_pair.dart';
import 'package:sewlect/features/feed/feed.dart';
import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect/features/profile/profile.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../helpers/app_test_harness.dart';
import '../helpers/fake_account_repository.dart';
import '../helpers/test_l10n.dart';

void main() {
  const settle = Duration(milliseconds: 600);
  const link = 'https://share.test/o/o1';

  late ProviderContainer container;

  Future<void> advance(WidgetTester tester) async {
    for (var pass = 0; pass < 8; pass++) {
      await tester.pump(settle);
    }
  }

  Future<void> pumpApp(
    WidgetTester tester, {
    TokenPair? stored,
    FakeAccountRepository? accounts,
    String? startedFrom,
  }) async {
    if (startedFrom != null) {
      tester.platformDispatcher.defaultRouteNameTestValue = startedFrom;
      addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
    }
    container = await testContainer(stored: stored, accounts: accounts);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const SewlectApp(),
      ),
    );
    await advance(tester);
  }

  Future<void> openLink(WidgetTester tester, String location) async {
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      SystemChannels.navigation.name,
      SystemChannels.navigation.codec.encodeMethodCall(
        MethodCall('pushRouteInformation', {
          'location': location,
          'state': null,
        }),
      ),
      (_) {},
    );
    await advance(tester);
  }

  Future<void> signIn(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField).first, 'daniel@sewlect.app');
    await tester.enterText(find.byType(TextField).last, 'pass1234');
    await tester.tap(find.text(testL10n.authSignIn));
    await advance(tester);
  }

  Future<void> endSession(WidgetTester tester, SignedOutReason reason) async {
    await container
        .read(sessionControllerProvider.notifier)
        .end(reason: reason);
    await advance(tester);
  }

  Future<void> tapBack(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel(testL10n.outfitBack).first);
    await advance(tester);
  }

  Future<void> dispose(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  }

  String location() =>
      container.read(appRouterProvider).routerDelegate.state.uri.path;

  bool canPop() => container.read(appRouterProvider).canPop();

  testWidgets('a cold start from a link opens the outfit', (tester) async {
    await pumpApp(tester, stored: storedPair, startedFrom: link);

    expect(location(), '/o/o1');
    expect(find.byType(OutfitOverviewPage), findsOneWidget);
    expect(canPop(), isFalse);

    await dispose(tester);
  });

  testWidgets('back from a linked outfit with nothing under it is the feed', (
    tester,
  ) async {
    await pumpApp(tester, stored: storedPair, startedFrom: link);

    await tapBack(tester);

    expect(location(), '/feed');
    expect(find.byType(FeedPage), findsOneWidget);

    await dispose(tester);
  });

  testWidgets('system back from a linked outfit is the feed too', (
    tester,
  ) async {
    await pumpApp(tester, stored: storedPair, startedFrom: link);

    expect(await tester.binding.handlePopRoute(), isTrue);
    await advance(tester);

    expect(location(), '/feed');

    await dispose(tester);
  });

  testWidgets('a signed out link opens after signing in, once', (tester) async {
    await pumpApp(tester, startedFrom: link);
    expect(location(), '/sign-in');

    await signIn(tester);
    expect(location(), '/o/o1');

    await tapBack(tester);
    await endSession(tester, SignedOutReason.signedOutByUser);
    await signIn(tester);

    expect(location(), '/feed');

    await dispose(tester);
  });

  testWidgets('a link opens after onboarding', (tester) async {
    final accounts = FakeAccountRepository(
      () async => testAccount(stylesChosen: false),
    );
    await pumpApp(
      tester,
      stored: storedPair,
      accounts: accounts,
      startedFrom: link,
    );
    expect(location(), '/onboarding/style');

    accounts.answer = null;
    container.invalidate(currentAccountProvider);
    await advance(tester);

    expect(location(), '/o/o1');

    await dispose(tester);
  });

  testWidgets('signing out forgets a waiting link', (tester) async {
    final accounts = FakeAccountRepository(
      () async => testAccount(stylesChosen: false),
    );
    await pumpApp(
      tester,
      stored: storedPair,
      accounts: accounts,
      startedFrom: link,
    );

    await endSession(tester, SignedOutReason.signedOutByUser);
    accounts.answer = null;
    await signIn(tester);

    expect(location(), '/feed');

    await dispose(tester);
  });

  testWidgets('a session that expires on an outfit reopens it', (tester) async {
    await pumpApp(tester, stored: storedPair);
    await openLink(tester, link);

    await endSession(tester, SignedOutReason.expired);
    expect(location(), '/sign-in');

    await signIn(tester);

    expect(location(), '/o/o1');

    await dispose(tester);
  });

  testWidgets('a link while running opens above the current tab', (
    tester,
  ) async {
    await pumpApp(tester, stored: storedPair);
    await tester.tap(
      find.descendant(
        of: find.byType(GlassNavBar),
        matching: find.text(testL10n.navSaved),
      ),
    );
    await advance(tester);

    await openLink(tester, link);

    expect(location(), '/o/o1');
    expect(canPop(), isTrue);

    await openLink(tester, link);
    await tapBack(tester);

    expect(location(), '/saved');

    await dispose(tester);
  });

  testWidgets('a link while signed out leaves the form and waits', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text(testL10n.authToCreateAccount));
    await advance(tester);

    await openLink(tester, link);
    expect(location(), '/create-account');

    await tester.tap(find.text(testL10n.authToSignIn));
    await advance(tester);
    await signIn(tester);

    expect(location(), '/o/o1');

    await dispose(tester);
  });

  testWidgets('back from the editor with nothing under it is the feed', (
    tester,
  ) async {
    await pumpApp(tester, stored: storedPair);
    container.read(appRouterProvider).go('/o/o1/adjust');
    await advance(tester);
    expect(canPop(), isFalse);

    await tapBack(tester);

    expect(location(), '/feed');

    await dispose(tester);
  });
}
