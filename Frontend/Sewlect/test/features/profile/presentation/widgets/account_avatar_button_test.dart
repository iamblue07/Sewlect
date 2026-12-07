import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/features/profile/profile.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_account_repository.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  late ProviderContainer container;
  late int taps;

  Future<void> pumpButton(WidgetTester tester, {Avatar? avatar}) async {
    usePhoneView(tester);
    taps = 0;
    container = await testContainer(
      accounts: FakeAccountRepository(() async => testAccount(avatar: avatar)),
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
          child: Center(child: AccountAvatarButton(onPressed: () => taps++)),
        ),
        disableAnimations: true,
      ),
    );
    await settleAssets(tester);
  }

  testWidgets('is named Profile and opens it', (tester) async {
    await pumpButton(tester);

    await tester.tap(find.bySemanticsLabel(testL10n.navProfile));

    expect(taps, 1);
  });

  testWidgets('shows the initial until there is a picture', (tester) async {
    await pumpButton(tester);

    expect(
      tester.widget<SewlectAvatar>(find.byType(SewlectAvatar)).image,
      isNull,
    );
  });

  testWidgets('shows the picture when there is one', (tester) async {
    await pumpButton(
      tester,
      avatar: Avatar(
        url: Uri.parse('https://r2.test/avatar'),
        updatedAt: DateTime.utc(2026, 12, 6),
      ),
    );

    expect(
      tester.widget<SewlectAvatar>(find.byType(SewlectAvatar)).image,
      isNotNull,
    );
  });

  testWidgets('shows nothing while the account is unknown', (tester) async {
    usePhoneView(tester);
    container = await testContainer();

    await tester.pumpWidget(
      pageHarness(
        container,
        Material(
          type: MaterialType.transparency,
          child: AccountAvatarButton(onPressed: () {}),
        ),
      ),
    );

    expect(find.byType(SewlectAvatar), findsNothing);
  });
}
