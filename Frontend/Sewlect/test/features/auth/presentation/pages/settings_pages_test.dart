import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/features/auth/auth.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_account_security_repository.dart';
import '../../../../helpers/fake_auth_repository.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  late FakeAuthRepository auth;
  late FakeAccountSecurityRepository security;
  late List<String> events;

  Future<void> pump(WidgetTester tester, Widget page) async {
    usePhoneView(tester);
    final container = await testContainer(auth: auth, security: security);
    await tester.pumpWidget(
      pageHarness(
        container,
        Scaffold(backgroundColor: Colors.transparent, body: page),
        disableAnimations: true,
      ),
    );
    await settleAssets(tester);
  }

  setUp(() {
    auth = FakeAuthRepository();
    security = FakeAccountSecurityRepository();
    events = [];
  });

  Widget settings() => SettingsPage(
    email: 'daniel@sewlect.app',
    onBack: () => events.add('back'),
    onChangePassword: () => events.add('password'),
  );

  Widget changePassword() => ChangePasswordPage(
    onBack: () => events.add('back'),
    onDone: () => events.add('done'),
  );

  Finder inSheet(String text) => find.descendant(
    of: find.byType(SewlectSheet),
    matching: find.widgetWithText(SewlectButton, text),
  );

  Future<void> openDeletion(WidgetTester tester) async {
    await tester.tap(find.text(testL10n.settingsDeleteAccount));
    await tester.pumpAndSettle();
  }

  Future<void> fillPasswords(
    WidgetTester tester, {
    String current = 'old-pass1',
    String next = 'new-pass1',
    String? confirmation,
  }) async {
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), current);
    await tester.enterText(fields.at(1), next);
    await tester.enterText(fields.at(2), confirmation ?? next);
    await tester.pump();
  }

  Future<void> submitPasswords(WidgetTester tester) async {
    await tester.tap(
      find.widgetWithText(SewlectButton, testL10n.settingsChangePassword),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the account and the version', (tester) async {
    await pump(tester, settings());

    expect(find.text('daniel@sewlect.app'), findsOneWidget);
    expect(find.text(testL10n.settingsSignedInAs), findsOneWidget);
    expect(find.text(testL10n.settingsVersion('1.0.0')), findsOneWidget);
    await tester.tap(find.text(testL10n.settingsChangePassword));

    expect(events, ['password']);
  });

  testWidgets('deleting the account is the last and quietest action', (
    tester,
  ) async {
    await pump(tester, settings());

    final signOut = find.widgetWithText(
      SewlectButton,
      testL10n.settingsSignOut,
    );
    final delete = find.widgetWithText(
      SewlectButton,
      testL10n.settingsDeleteAccount,
    );

    expect(
      tester.getTopLeft(delete).dy,
      greaterThan(tester.getBottomLeft(signOut).dy),
    );
    expect(
      tester.getSize(delete).width,
      lessThan(tester.getSize(signOut).width),
    );
  });

  testWidgets('a user has no admin console row', (tester) async {
    await pump(tester, settings());

    expect(find.text(testL10n.settingsAdminConsole), findsNothing);
    expect(find.text(testL10n.settingsAdminSection), findsNothing);
  });

  testWidgets('an admin opens the console from Settings', (tester) async {
    await pump(
      tester,
      SettingsPage(
        email: 'daniel@sewlect.app',
        onBack: () => events.add('back'),
        onChangePassword: () => events.add('password'),
        onOpenAdmin: () => events.add('admin'),
      ),
    );

    await tester.tap(find.text(testL10n.settingsAdminConsole));

    expect(events, ['admin']);
  });

  testWidgets('sign out is confirmed first', (tester) async {
    await pump(tester, settings());

    await tester.tap(find.text(testL10n.settingsSignOut));
    await tester.pumpAndSettle();
    expect(find.text(testL10n.settingsSignOutTitle), findsOneWidget);

    await tester.tap(inSheet(testL10n.settingsCancel));
    await tester.pumpAndSettle();
    expect(auth.signOuts, 0);

    await tester.tap(find.text(testL10n.settingsSignOut));
    await tester.pumpAndSettle();
    await tester.tap(inSheet(testL10n.settingsSignOut));
    await tester.pumpAndSettle();

    expect(auth.signOuts, 1);
  });

  testWidgets('delete waits for a password', (tester) async {
    await pump(tester, settings());
    await openDeletion(tester);

    SewlectButton delete() =>
        tester.widget<SewlectButton>(inSheet(testL10n.settingsDeleteAccount));

    expect(find.text(testL10n.settingsDeleteBody), findsOneWidget);
    expect(delete().onPressed, isNull);

    await tester.enterText(find.byType(TextField), 'pass1234');
    await tester.pump();
    expect(delete().onPressed, isNotNull);

    await tester.tap(inSheet(testL10n.settingsDeleteAccount));
    await tester.pumpAndSettle();

    expect(security.deletions, ['pass1234']);
    expect(find.byType(SewlectSheet), findsNothing);
  });

  testWidgets('a wrong password keeps the sheet', (tester) async {
    security.deleteAnswer = (_) async => AccountDeletion.wrongPassword;
    await pump(tester, settings());
    await openDeletion(tester);

    await tester.enterText(find.byType(TextField), 'wrong');
    await tester.pump();
    await tester.tap(inSheet(testL10n.settingsDeleteAccount));
    await tester.pumpAndSettle();

    expect(find.text(testL10n.settingsWrongPassword), findsOneWidget);
    expect(find.byType(SewlectSheet), findsOneWidget);
  });

  testWidgets('a changed password leaves the page', (tester) async {
    await pump(tester, changePassword());

    await fillPasswords(tester);
    await submitPasswords(tester);

    expect(security.changes, [('old-pass1', 'new-pass1')]);
    expect(events, ['done']);
    expect(find.text(testL10n.settingsPasswordChanged), findsOneWidget);
    await tester.pump(const ToastSpec().infoDisplay);
    await tester.pumpAndSettle();
  });

  testWidgets('a wrong current password is an error on it', (tester) async {
    security.changeAnswer = (_, _) async =>
        const PasswordChange.wrongPassword();
    await pump(tester, changePassword());

    await fillPasswords(tester);
    await submitPasswords(tester);

    expect(find.text(testL10n.settingsWrongCurrentPassword), findsOneWidget);
    expect(events, isEmpty);
  });

  testWidgets('changing the password warns about other devices', (
    tester,
  ) async {
    await pump(tester, changePassword());

    expect(find.text(testL10n.settingsPasswordWarning), findsOneWidget);
    expect(
      tester.getBottomLeft(find.text(testL10n.settingsPasswordWarning)).dy,
      lessThan(
        tester
            .getTopLeft(
              find.widgetWithText(
                SewlectButton,
                testL10n.settingsChangePassword,
              ),
            )
            .dy,
      ),
    );
  });

  testWidgets('an unchanged password is refused before sending', (
    tester,
  ) async {
    await pump(tester, changePassword());

    await fillPasswords(tester, next: 'old-pass1');
    await submitPasswords(tester);

    expect(find.text(testL10n.settingsPasswordUnchanged), findsOneWidget);
    expect(security.changes, isEmpty);
  });

  testWidgets('a mismatch is refused before sending', (tester) async {
    await pump(tester, changePassword());

    await fillPasswords(tester, confirmation: 'new-pass2');
    await submitPasswords(tester);

    expect(find.text(testL10n.settingsPasswordMismatch), findsOneWidget);
    expect(security.changes, isEmpty);
  });

  testWidgets('golden: settings', tags: goldenTag, (tester) async {
    await pump(tester, settings());

    await expectScreenGolden('settings');
  });

  testWidgets('golden: delete sheet', tags: goldenTag, (tester) async {
    await pump(tester, settings());
    await openDeletion(tester);

    await expectScreenGolden('settings_delete');
  });

  testWidgets('golden: change password error', tags: goldenTag, (tester) async {
    security.changeAnswer = (_, _) async =>
        const PasswordChange.wrongPassword();
    await pump(tester, changePassword());
    await fillPasswords(tester);
    await submitPasswords(tester);

    await expectScreenGolden('change_password_error');
  });
}
