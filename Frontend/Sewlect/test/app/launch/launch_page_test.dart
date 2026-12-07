import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/app/launch/launch_page.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/profile/profile.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/app_test_harness.dart';
import '../../helpers/fake_account_repository.dart';
import '../../helpers/test_l10n.dart';

void main() {
  Future<void> pumpLaunch(
    WidgetTester tester,
    FakeAccountRepository accounts, {
    bool animating = false,
    bool disableAnimations = false,
  }) async {
    final container = await testContainer(
      stored: storedPair,
      accounts: accounts,
    );
    container.listen(currentAccountProvider, (_, _) {});
    usePhoneView(tester);
    await tester.pumpWidget(
      pageHarness(
        container,
        const LaunchPage(),
        disableAnimations: disableAnimations,
      ),
    );
    await settleAssets(tester, animating: animating);
  }

  testWidgets('loading shows only the centred mark', tags: goldenTag, (
    tester,
  ) async {
    final pending = Completer<Account>();
    await pumpLaunch(tester, FakeAccountRepository(() => pending.future));

    expect(find.byType(SewlectButton), findsNothing);
    final mark = tester.getCenter(find.byType(SewlectMark));
    expect(mark.dx, phoneSize.width / 2);
    expect(mark.dy, phoneSize.height / 2);
    await expectScreenGolden('launch_loading');
  });

  testWidgets(
    'the glint starts from the still mark and ends on it',
    tags: goldenTag,
    (tester) async {
      final pending = Completer<Account>();
      await pumpLaunch(
        tester,
        FakeAccountRepository(() => pending.future),
        animating: true,
      );
      await expectScreenGolden('launch_first_frame');

      await tester.pumpAndSettle();
      await expectScreenGolden('launch_loading');
    },
  );

  testWidgets('under reduced motion nothing on the launch screen moves', (
    tester,
  ) async {
    final pending = Completer<Account>();
    await pumpLaunch(
      tester,
      FakeAccountRepository(() => pending.future),
      animating: true,
      disableAnimations: true,
    );
    await tester.pump();

    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a failure shows the message and a retry', tags: goldenTag, (
    tester,
  ) async {
    await pumpLaunch(
      tester,
      FakeAccountRepository(() async => throw const AppFailure.network()),
    );

    expect(find.text(testL10n.failureNetwork), findsOneWidget);
    expect(find.text(testL10n.launchRetry), findsOneWidget);
    final mark = tester.getCenter(find.byType(SewlectMark));
    expect(mark.dy, phoneSize.height / 2);
    await expectScreenGolden('launch_failure');
  });

  testWidgets('a non-app error still shows a generic message', (tester) async {
    await pumpLaunch(
      tester,
      FakeAccountRepository(() async => throw StateError('boom')),
    );

    expect(find.text(testL10n.failureUnexpected), findsOneWidget);
  });
}
