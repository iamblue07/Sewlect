import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/admin/domain/enums/admin_user_role.dart';
import 'package:sewlect/features/admin/presentation/widgets/admin_user_row.dart';
import 'package:sewlect/features/admin/presentation/widgets/users_section.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_admin_users.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  const debounce = Duration(milliseconds: 300);
  const selfId = '0b6e7c1e-4d51-4c1c-9d8e-5d6f2b9a1c10';
  const tall = Size(390, 2600);

  late FakeAdminUsersRepository users;

  setUp(() {
    users = FakeAdminUsersRepository([
      testAdminUser('ana@sewlect.app', freeTryonUsed: true, completedTryons: 3),
      testAdminUser('bea@sewlect.app', role: AdminUserRole.premium),
      testAdminUser('boss@sewlect.app', role: AdminUserRole.admin),
      testAdminUser('cleo@sewlect.app'),
      testAdminUser(
        'daniel@sewlect.app',
        id: selfId,
        role: AdminUserRole.admin,
      ),
    ]);
  });

  Future<void> pump(
    WidgetTester tester, {
    Size size = phoneSize,
  }) async {
    tester.view
      ..physicalSize = size * goldenPixelRatio
      ..devicePixelRatio = goldenPixelRatio;
    addTearDown(tester.view.reset);
    final container = await testContainer(
      stored: storedPair,
      adminUsers: users,
    );
    await tester.pumpWidget(
      pageHarness(
        container,
        const Scaffold(
          backgroundColor: Colors.transparent,
          body: SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: UsersSection(),
          ),
        ),
        disableAnimations: true,
      ),
    );
    await settleAssets(tester);
  }

  Finder row(String email) => find.byKey(
    ValueKey(users.users.firstWhere((user) => user.email == email).id),
  );

  Finder inRow(String email, Finder finder) =>
      find.descendant(of: row(email), matching: finder);

  Finder control(String email) =>
      inRow(email, find.byType(SewlectSegmentedControl));

  int selected(WidgetTester tester, String email) =>
      tester.widget<SewlectSegmentedControl>(control(email)).selectedIndex;

  Finder inSheet(String text) =>
      find.descendant(of: find.byType(SewlectSheet), matching: find.text(text));

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump();
  }

  Future<void> choosePremium(WidgetTester tester, String email) async {
    await tester.tap(inRow(email, find.text(testL10n.adminUsersPremium)));
    await settleAssets(tester);
  }

  Future<void> choose(WidgetTester tester, String label) async {
    await tester.tap(inSheet(label));
    await settleAssets(tester);
  }

  group('listing', () {
    testWidgets('shows every account with what it did', (tester) async {
      await pump(tester);

      expect(find.byType(AdminUserRow), findsNWidgets(5));
      expect(find.text(testL10n.adminUsersCount(5)), findsOneWidget);
      expect(
        find.text(
          '${testL10n.adminUsersJoined('Dec 1, 2026')} · '
          '${testL10n.adminUsersTryons(3)} · '
          '${testL10n.adminUsersFreeUsed}',
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining(testL10n.adminUsersFreeAvailable),
        findsOneWidget,
      );
      expect(users.searches, [('', 0)]);
    });

    testWidgets('the free try-on shows only on a standard row', (tester) async {
      await pump(tester);

      Finder free(String email) => inRow(
        email,
        find.textContaining(RegExp('free try-on (used|available)')),
      );

      expect(free('ana@sewlect.app'), findsOneWidget);
      expect(free('cleo@sewlect.app'), findsOneWidget);
      expect(free('daniel@sewlect.app'), findsNothing);
      expect(free('bea@sewlect.app'), findsNothing);
      expect(free('boss@sewlect.app'), findsNothing);
      expect(
        inRow(
          'bea@sewlect.app',
          find.text(
            '${testL10n.adminUsersJoined('Dec 1, 2026')} · '
            '${testL10n.adminUsersTryons(2)}',
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('the search reads as a search', (tester) async {
      await pump(tester);

      final field = find.byType(SewlectTextField);
      expect(
        tester.widget<SewlectTextField>(field).leadingIcon,
        SewlectIconName.search,
      );
      expect(find.text(testL10n.adminUsersSearchHint), findsOneWidget);
      expect(
        find.bySemanticsLabel(testL10n.adminUsersSearchClear),
        findsNothing,
      );
    });

    testWidgets('Premium shows the role chosen, standard the other', (
      tester,
    ) async {
      await pump(tester);

      expect(selected(tester, 'ana@sewlect.app'), 0);
      expect(selected(tester, 'bea@sewlect.app'), 1);
    });

    testWidgets('an admin and yourself carry a tag and no control', (
      tester,
    ) async {
      await pump(tester);

      for (final email in ['boss@sewlect.app', 'daniel@sewlect.app']) {
        expect(control(email), findsNothing, reason: email);
        expect(
          inRow(email, find.text(testL10n.adminUsersAdminTag)),
          findsOneWidget,
          reason: email,
        );
      }
      expect(control('ana@sewlect.app'), findsOneWidget);
      expect(
        inRow('ana@sewlect.app', find.text(testL10n.adminUsersAdminTag)),
        findsNothing,
      );
    });

    testWidgets('your own row has no control, whatever its role', (
      tester,
    ) async {
      final index = users.users.indexWhere((user) => user.id == selfId);
      users.users[index] = testAdminUser('daniel@sewlect.app', id: selfId);
      await pump(tester);

      expect(control('daniel@sewlect.app'), findsNothing);
      expect(
        inRow('daniel@sewlect.app', find.text(testL10n.adminUsersAdminTag)),
        findsOneWidget,
      );
    });

    testWidgets('a long email is shortened in the middle', (tester) async {
      const long = 'someone.with.a.very.long.address.indeed'
          '@some-long-domain.example.com';
      users.users.add(testAdminUser(long));
      await pump(tester);

      expect(find.text(long), findsNothing);
      expect(find.textContaining('…'), findsOneWidget);
      expect(find.bySemanticsLabel(long), findsWidgets);
    });

    testWidgets('nobody at all says so', (tester) async {
      users.users.clear();
      await pump(tester);

      expect(find.text(testL10n.adminUsersNone), findsOneWidget);
    });

    testWidgets('a failed first load offers a retry', (tester) async {
      users.searchFailure = const AppFailure.network();
      await pump(tester);

      expect(find.text(testL10n.failureRetry), findsOneWidget);

      users.searchFailure = null;
      await tester.tap(find.text(testL10n.failureRetry));
      await settleAssets(tester);

      expect(find.byType(AdminUserRow), findsNWidgets(5));
    });
  });

  group('paging', () {
    setUp(() {
      users.users
        ..clear()
        ..addAll([
          for (var i = 0; i < 25; i++)
            testAdminUser('user${i.toString().padLeft(2, '0')}@sewlect.app'),
        ]);
    });

    testWidgets('twenty at a time, then Show more', (tester) async {
      await pump(tester, size: tall);

      expect(find.byType(AdminUserRow), findsNWidgets(20));
      expect(find.text(testL10n.adminUsersCount(25)), findsOneWidget);

      await tester.ensureVisible(find.text(testL10n.adminUsersShowMore));
      await tester.pumpAndSettle();
      await tester.tap(find.text(testL10n.adminUsersShowMore));
      await settleAssets(tester);

      expect(find.byType(AdminUserRow), findsNWidgets(25));
      expect(find.text(testL10n.adminUsersShowMore), findsNothing);
      expect(users.searches, [('', 0), ('', 1)]);
    });

    testWidgets('a short list has no Show more', (tester) async {
      users.users.removeRange(5, 25);
      await pump(tester);

      expect(find.byType(AdminUserRow), findsNWidgets(5));
      expect(find.text(testL10n.adminUsersShowMore), findsNothing);
    });
  });

  group('search', () {
    testWidgets('waits for a pause, trimmed and in lower case', (
      tester,
    ) async {
      await pump(tester);

      await type(tester, '  BEA ');
      await tester.pump(debounce - const Duration(milliseconds: 1));
      expect(users.searches, [('', 0)]);

      await tester.pump(const Duration(milliseconds: 1));
      await settleAssets(tester);

      expect(users.searches, [('', 0), ('bea', 0)]);
      expect(find.byType(AdminUserRow), findsOneWidget);
      expect(find.text(testL10n.adminUsersCount(1)), findsOneWidget);
    });

    testWidgets('typing on asks once, for the last text', (tester) async {
      await pump(tester);

      for (final text in ['b', 'be', 'bea']) {
        await type(tester, text);
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pump(debounce);
      await settleAssets(tester);

      expect(users.searches, [('', 0), ('bea', 0)]);
    });

    testWidgets('nothing found names what was searched', (tester) async {
      await pump(tester);

      await type(tester, 'zed');
      await tester.pump(debounce);
      await settleAssets(tester);

      expect(find.text(testL10n.adminUsersEmpty('zed')), findsOneWidget);
      expect(find.byType(AdminUserRow), findsNothing);
    });

    testWidgets('clearing the text lists everyone again', (tester) async {
      await pump(tester);
      await type(tester, 'bea');
      await tester.pump(debounce);
      await settleAssets(tester);

      await type(tester, '');
      await tester.pump(debounce);
      await settleAssets(tester);

      expect(find.byType(AdminUserRow), findsNWidgets(5));
    });

    testWidgets('the clear button empties the field and lists everyone', (
      tester,
    ) async {
      await pump(tester);
      await type(tester, 'bea');
      await tester.pump(debounce);
      await settleAssets(tester);
      expect(find.byType(AdminUserRow), findsOneWidget);

      await tester.tap(find.byType(SewlectIconButton));
      await tester.pump();
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
      await tester.pump(debounce);
      await settleAssets(tester);

      expect(find.byType(AdminUserRow), findsNWidgets(5));
      expect(find.byType(SewlectIconButton), findsNothing);
      expect(users.searches.last, ('', 0));
    });
  });

  group('changing a role', () {
    testWidgets('asks first, and cancelling changes nothing', (tester) async {
      await pump(tester);

      await choosePremium(tester, 'ana@sewlect.app');

      expect(
        inSheet(testL10n.adminUsersMakePremiumTitle('ana@sewlect.app')),
        findsOneWidget,
      );
      expect(inSheet(testL10n.adminUsersMakePremiumBody), findsOneWidget);
      expect(users.changes, isEmpty);

      await choose(tester, testL10n.adminCancel);

      expect(users.changes, isEmpty);
      expect(selected(tester, 'ana@sewlect.app'), 0);
    });

    testWidgets('confirming makes the account Premium', (tester) async {
      await pump(tester);

      await choosePremium(tester, 'ana@sewlect.app');
      await choose(tester, testL10n.adminUsersMakePremium);

      expect(users.changes, [('id-ana@sewlect.app', true)]);
      expect(selected(tester, 'ana@sewlect.app'), 1);
    });

    testWidgets('removing Premium asks first and puts it back to standard', (
      tester,
    ) async {
      await pump(tester);

      await tester.tap(
        inRow('bea@sewlect.app', find.text(testL10n.adminUsersStandard)),
      );
      await settleAssets(tester);
      expect(
        inSheet(testL10n.adminUsersRemovePremiumTitle('bea@sewlect.app')),
        findsOneWidget,
      );
      expect(inSheet(testL10n.adminUsersRemovePremiumBody), findsOneWidget);
      await choose(tester, testL10n.adminUsersRemovePremium);

      expect(users.changes, [('id-bea@sewlect.app', false)]);
      expect(selected(tester, 'bea@sewlect.app'), 0);
    });

    testWidgets('the row shows progress while the change is on its way', (
      tester,
    ) async {
      final gate = Completer<void>();
      users.gate = gate;
      await pump(tester);

      await choosePremium(tester, 'ana@sewlect.app');
      await choose(tester, testL10n.adminUsersMakePremium);

      expect(control('ana@sewlect.app'), findsNothing);
      expect(
        inRow('ana@sewlect.app', find.byType(SewlectProgressBar)),
        findsOneWidget,
      );

      gate.complete();
      await settleAssets(tester);

      expect(selected(tester, 'ana@sewlect.app'), 1);
    });

    testWidgets('a failure leaves the row as it was and says why', (
      tester,
    ) async {
      users.changeFailure = const AppFailure.network();
      await pump(tester);

      await choosePremium(tester, 'ana@sewlect.app');
      await choose(tester, testL10n.adminUsersMakePremium);

      expect(users.changes, [('id-ana@sewlect.app', true)]);
      expect(selected(tester, 'ana@sewlect.app'), 0);
      expect(find.byType(SewlectToast), findsOneWidget);
    });

    testWidgets('a conflict says the role can not be changed here', (
      tester,
    ) async {
      users.changeFailure = const AppFailure.conflict();
      await pump(tester);

      await choosePremium(tester, 'ana@sewlect.app');
      await choose(tester, testL10n.adminUsersMakePremium);

      expect(selected(tester, 'ana@sewlect.app'), 0);
      expect(find.text(testL10n.adminUsersRoleConflict), findsOneWidget);
    });
  });

  group('goldens', () {
    testWidgets('accounts of every kind', tags: goldenTag, (tester) async {
      await pump(tester, size: const Size(390, 900));

      await expectScreenGolden('admin_users_mixed');
    });

    testWidgets('a search with nothing found', tags: goldenTag, (tester) async {
      await pump(tester, size: const Size(390, 500));
      await type(tester, 'zed');
      await tester.pump(debounce);
      await settleAssets(tester);

      await expectScreenGolden('admin_users_empty');
    });

    testWidgets('the question before Premium', tags: goldenTag, (
      tester,
    ) async {
      await pump(tester);
      await choosePremium(tester, 'ana@sewlect.app');

      await expectScreenGolden('admin_users_confirm');
    });
  });
}
