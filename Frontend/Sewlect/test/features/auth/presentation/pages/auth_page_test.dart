import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/auth/auth.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_auth_repository.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  Future<FakeAuthRepository> pumpPage(
    WidgetTester tester,
    AuthMode mode, {
    VoidCallback? onSwitchMode,
  }) async {
    final auth = FakeAuthRepository();
    final container = await testContainer(auth: auth);
    usePhoneView(tester);
    await tester.pumpWidget(
      pageHarness(
        container,
        AuthPage(mode: mode, onSwitchMode: onSwitchMode ?? () {}),
      ),
    );
    await settleAssets(tester);
    return auth;
  }

  Future<void> submit(WidgetTester tester, AuthMode mode) async {
    await tester.tap(
      find.text(
        mode == AuthMode.signIn
            ? testL10n.authSignIn
            : testL10n.authCreateAccount,
      ),
    );
    await settleAssets(tester);
  }

  for (final mode in AuthMode.values) {
    testWidgets('${mode.name} when empty', tags: goldenTag, (tester) async {
      await pumpPage(tester, mode);

      await expectScreenGolden('auth_${mode.name}_empty');
    });

    testWidgets('${mode.name} with validation issues', tags: goldenTag, (
      tester,
    ) async {
      await pumpPage(tester, mode);
      await tester.enterText(find.byType(TextField).first, 'daniel@');
      await submit(tester, mode);

      await expectScreenGolden('auth_${mode.name}_issues');
    });
  }

  testWidgets('a wrong password shows the form notice', (tester) async {
    final auth = await pumpPage(tester, AuthMode.signIn);
    auth.failure = const AppFailure.unauthenticated();
    await tester.enterText(find.byType(TextField).first, 'daniel@sewlect.app');
    await tester.enterText(find.byType(TextField).last, 'wrong-pass');
    await submit(tester, AuthMode.signIn);

    expect(find.byType(SewlectNotice), findsOneWidget);
    expect(find.text(testL10n.authWrongCredentials), findsOneWidget);
  });

  testWidgets('a taken email shows the field error and the sign-in link', (
    tester,
  ) async {
    var switched = 0;
    final auth = await pumpPage(
      tester,
      AuthMode.createAccount,
      onSwitchMode: () => switched++,
    );
    auth.failure = const AppFailure.conflict();
    await tester.enterText(find.byType(TextField).first, 'daniel@sewlect.app');
    await tester.enterText(find.byType(TextField).last, 'pass1234');
    await submit(tester, AuthMode.createAccount);

    expect(find.text(testL10n.authEmailTaken), findsOneWidget);

    await tester.tap(find.text(testL10n.authSignInInstead));

    expect(switched, 1);
  });

  testWidgets('the password field asks for the right autofill hint', (
    tester,
  ) async {
    Iterable<String>? hintsOf() =>
        tester.widget<TextField>(find.byType(TextField).last).autofillHints;

    await pumpPage(tester, AuthMode.signIn);
    expect(hintsOf(), [AutofillHints.password]);

    await pumpPage(tester, AuthMode.createAccount);
    expect(hintsOf(), [AutofillHints.newPassword]);
  });

  testWidgets('done on the password field submits', (tester) async {
    final auth = await pumpPage(tester, AuthMode.signIn);
    await tester.enterText(find.byType(TextField).first, 'daniel@sewlect.app');
    await tester.enterText(find.byType(TextField).last, 'pass1234');

    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(auth.calls, hasLength(1));
  });

  testWidgets('the focused field stays visible above the keyboard', (
    tester,
  ) async {
    await pumpPage(tester, AuthMode.signIn);
    tester.view.viewInsets = const FakeViewPadding(bottom: 700);

    await tester.tap(find.byType(TextField).last);
    await tester.pumpAndSettle();

    final fieldBottom = tester.getBottomLeft(find.byType(TextField).last).dy;
    expect(fieldBottom, lessThanOrEqualTo(phoneSize.height - 700 / 2));
  });
}
