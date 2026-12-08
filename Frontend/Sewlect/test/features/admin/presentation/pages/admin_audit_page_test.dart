import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/admin/domain/enums/audit_attribute.dart';
import 'package:sewlect/features/admin/domain/enums/audit_review_status.dart';
import 'package:sewlect/features/admin/domain/enums/audit_role.dart';
import 'package:sewlect/features/admin/domain/enums/audit_verdict.dart';
import 'package:sewlect/features/admin/domain/models/catalog_audit.dart';
import 'package:sewlect/features/admin/presentation/pages/admin_audit_page.dart';
import 'package:sewlect/features/admin/presentation/state/admin_labels.dart';
import 'package:sewlect/features/admin/presentation/widgets/audit_card.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_admin.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  late FakeAdminAuditRepository audits;
  late FakeAdminJobsRepository jobs;
  late List<String> events;

  setUp(() {
    audits = FakeAdminAuditRepository(
      open: [
        testAudit(),
        testAudit(id: 'audit-2', name: 'Grey shorts', role: AuditRole.bottom),
        testAudit(
          id: 'audit-3',
          name: 'Gift box',
          verdict: AuditVerdict.retire,
          suggestions: const [],
        ),
      ],
    );
    jobs = FakeAdminJobsRepository();
    events = [];
  });

  Future<void> pump(WidgetTester tester) async {
    usePhoneView(tester);
    final container = await testContainer(adminAudit: audits, adminJobs: jobs);
    await tester.pumpWidget(
      pageHarness(
        container,
        Scaffold(
          backgroundColor: Colors.transparent,
          body: AdminAuditPage(
            onBack: () => events.add('back'),
            onOpenJob: (id) => events.add('job:$id'),
          ),
        ),
        disableAnimations: true,
      ),
    );
    await settleAssets(tester);
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await settleAssets(tester);
  }

  Finder text(String value) => find.text(value);

  /// The filter chip, which sits above any chip on the card.
  Finder filterChip(String label) =>
      find.widgetWithText(SewlectChip, label).first;

  Future<void> openFilters(WidgetTester tester) async {
    await tester.tap(
      find.widgetWithText(SewlectButton, testL10n.adminAuditShowFilters(0)),
    );
    await settleAssets(tester);
  }

  Finder card(String name) =>
      find.descendant(of: find.byType(AuditCard), matching: find.text(name));

  testWidgets('shows the worst card first with how many are waiting', (
    tester,
  ) async {
    await pump(tester);

    expect(card('Navy shirt'), findsOneWidget);
    expect(text(testL10n.adminAuditCount(3)), findsOneWidget);
    expect(text(testL10n.adminAuditApply(2)), findsOneWidget);
  });

  testWidgets('switching a change off applies only the others', (tester) async {
    await pump(tester);

    await tapVisible(tester, text(testL10n.adminAuditUsingChange).first);

    expect(text(testL10n.adminAuditApply(1)), findsOneWidget);

    await tapVisible(tester, text(testL10n.adminAuditApply(1)));

    expect(audits.applied.single.$1, 'audit-1');
    expect(audits.applied.single.$2, {AuditAttribute.baseColour: 'Navy Blue'});
    expect(card('Grey shorts'), findsOneWidget);
  });

  testWidgets('with every change off there is nothing to apply', (
    tester,
  ) async {
    await pump(tester);

    await tapVisible(tester, text(testL10n.adminAuditUsingChange).first);
    await tapVisible(tester, text(testL10n.adminAuditUsingChange).last);

    expect(find.textContaining('Apply'), findsNothing);
    expect(audits.applied, isEmpty);
  });

  testWidgets('a value changed by hand on a review card is applied', (
    tester,
  ) async {
    audits.open
      ..clear()
      ..add(testAudit(verdict: AuditVerdict.review, suggestions: const []));
    await pump(tester);
    expect(find.textContaining('Apply'), findsNothing);

    await tapVisible(tester, text(testL10n.adminAuditEdit).last);
    await tester.tap(text('Navy Blue'));
    await settleAssets(tester);

    expect(
      text(testL10n.adminAuditChange('Blue', 'Navy Blue')),
      findsOneWidget,
    );
    await tapVisible(tester, text(testL10n.adminAuditApply(1)));

    expect(audits.applied.single.$2, {AuditAttribute.baseColour: 'Navy Blue'});
  });

  testWidgets('picking the current value takes the change back', (
    tester,
  ) async {
    audits.open
      ..clear()
      ..add(testAudit(verdict: AuditVerdict.review, suggestions: const []));
    await pump(tester);
    await tapVisible(tester, text(testL10n.adminAuditEdit).last);
    await tester.tap(text('Navy Blue'));
    await settleAssets(tester);

    // The card's current colour is "Blue".
    await tapVisible(tester, text(testL10n.adminAuditEdit).last);
    await tester.tap(
      find.descendant(
        of: find.byType(SewlectSheet),
        matching: find.text('Blue'),
      ),
    );
    await settleAssets(tester);

    expect(find.textContaining('Apply'), findsNothing);
    expect(text(testL10n.adminAuditEdited), findsNothing);
  });

  testWidgets('an edited value is the one sent', (tester) async {
    await pump(tester);

    await tapVisible(tester, text(testL10n.adminAuditEdit).first);
    await tester.tap(text('Black'));
    await settleAssets(tester);

    expect(text(testL10n.adminAuditChange('Men', 'Black')), findsOneWidget);
    expect(text(testL10n.adminAuditEdited), findsOneWidget);

    await tapVisible(tester, text(testL10n.adminAuditApply(2)));

    expect(audits.applied.single.$1, 'audit-1');
    expect(audits.applied.single.$2, {
      AuditAttribute.gender: 'Black',
      AuditAttribute.baseColour: 'Navy Blue',
    });
  });

  testWidgets('Undo after an apply reverts it', (tester) async {
    await pump(tester);
    await tapVisible(tester, text(testL10n.adminAuditApply(2)));

    expect(text(testL10n.adminAuditApplied), findsOneWidget);

    await tester.tap(text(testL10n.adminUndo));
    await settleAssets(tester);

    expect(audits.reverted, ['audit-1']);
    expect(card('Navy shirt'), findsOneWidget);
  });

  testWidgets('swiping right applies the card as shown', (tester) async {
    await pump(tester);

    await tester.fling(find.byType(AuditCard), const Offset(600, 0), 2000);
    await settleAssets(tester);

    expect(audits.applied.map((call) => call.$1), ['audit-1']);
    expect(audits.dismissed, isEmpty);
  });

  testWidgets('swiping left dismisses the card', (tester) async {
    await pump(tester);

    await tester.fling(find.byType(AuditCard), const Offset(-600, 0), 2000);
    await settleAssets(tester);

    expect(audits.dismissed, ['audit-1']);
    expect(audits.applied, isEmpty);
  });

  testWidgets('Undo after a dismiss reopens it', (tester) async {
    await pump(tester);
    await tapVisible(tester, text(testL10n.adminAuditLooksFine));

    await tester.tap(text(testL10n.adminUndo));
    await settleAssets(tester);

    expect(audits.dismissed, ['audit-1']);
    expect(audits.reopened, ['audit-1']);
  });

  testWidgets('a failed swipe leaves the card where it was', (tester) async {
    await pump(tester);
    audits.failure = const AppFailure.upstream();

    await tester.fling(find.byType(AuditCard), const Offset(600, 0), 2000);
    await settleAssets(tester);

    expect(audits.applied, isEmpty);
    expect(card('Navy shirt'), findsOneWidget);
  });

  group('a retire card', () {
    Future<void> toRetireCard(WidgetTester tester) async {
      await pump(tester);
      await openFilters(tester);
      await tester.tap(filterChip(testL10n.verdictLabel(AuditVerdict.retire)));
      await settleAssets(tester);
    }

    testWidgets('cannot be swiped either way', (tester) async {
      await toRetireCard(tester);
      expect(card('Gift box'), findsOneWidget);

      await tester.fling(find.byType(AuditCard), const Offset(600, 0), 2000);
      await settleAssets(tester);
      await tester.fling(find.byType(AuditCard), const Offset(-600, 0), 2000);
      await settleAssets(tester);

      expect(audits.applied, isEmpty);
      expect(audits.dismissed, isEmpty);
      expect(audits.retired, isEmpty);
      expect(card('Gift box'), findsOneWidget);
    });

    testWidgets('is retired at once, with no pop-up', (tester) async {
      await toRetireCard(tester);

      await tapVisible(
        tester,
        find.widgetWithText(SewlectButton, testL10n.adminAuditRetire),
      );

      expect(find.byType(SewlectSheet), findsNothing);
      expect(audits.retired, ['audit-3']);
    });
  });

  testWidgets('the verdict filter narrows the queue', (tester) async {
    await pump(tester);

    await openFilters(tester);
    await tester.tap(filterChip(testL10n.verdictLabel(AuditVerdict.fix)));
    await settleAssets(tester);

    expect(text(testL10n.adminAuditCount(2)), findsOneWidget);
  });

  testWidgets('filters start hidden and, hidden again, say they are on', (
    tester,
  ) async {
    await pump(tester);
    final fix = testL10n.verdictLabel(AuditVerdict.fix);
    expect(find.text(testL10n.adminAuditAllVerdicts), findsNothing);

    await openFilters(tester);
    await tester.tap(filterChip(fix));
    await settleAssets(tester);
    await tester.tap(
      find.widgetWithText(SewlectButton, testL10n.adminAuditHideFilters),
    );
    await settleAssets(tester);

    expect(find.text(testL10n.adminAuditAllVerdicts), findsNothing);
    expect(
      find.widgetWithText(SewlectButton, testL10n.adminAuditShowFilters(1)),
      findsOneWidget,
    );
  });

  testWidgets('the role filter narrows the queue', (tester) async {
    await pump(tester);

    await openFilters(tester);
    await tester.tap(filterChip(testL10n.roleLabel(AuditRole.bottom)));
    await settleAssets(tester);

    expect(card('Grey shorts'), findsOneWidget);
    expect(text(testL10n.adminAuditCount(1)), findsOneWidget);
  });

  testWidgets('says so when the queue is empty', (tester) async {
    audits.open.clear();
    await pump(tester);

    expect(text(testL10n.adminAuditEmpty), findsOneWidget);
  });

  testWidgets('Reviewed lists decided audits and reverts an applied one', (
    tester,
  ) async {
    audits.decided.addAll([
      testAudit(
        id: 'done-1',
        name: 'Red scarf',
        status: AuditReviewStatus.applied,
        appliedChanges: const [
          AuditChange(
            field: 'GENDER',
            before: 'Men',
            after: 'Women',
            byHand: true,
          ),
        ],
      ),
      testAudit(
        id: 'done-2',
        name: 'Old hat',
        status: AuditReviewStatus.dismissed,
      ),
    ]);
    await pump(tester);

    await tester.tap(text(testL10n.adminAuditReviewedTab));
    await settleAssets(tester);

    expect(text('Red scarf'), findsOneWidget);
    expect(text('Old hat'), findsOneWidget);
    expect(text(testL10n.adminAuditChange('Men', 'Women')), findsOneWidget);
    expect(text(testL10n.adminAuditByHand), findsOneWidget);

    await tapVisible(tester, text(testL10n.adminAuditRevert));

    expect(audits.reverted, ['done-1']);

    await tapVisible(tester, text(testL10n.adminAuditReopen));

    expect(audits.reopened, ['done-2']);
  });

  testWidgets('the bulk sheet starts a job and opens it', (tester) async {
    await pump(tester);

    await tester.tap(find.bySemanticsLabel(testL10n.adminBulkAction));
    await settleAssets(tester);
    await tester.tap(text(testL10n.adminBulkApply(40)));
    await settleAssets(tester);
    await tester.tap(find.text(testL10n.adminJobStartConfirm));
    await settleAssets(tester);

    expect(audits.previews, [0.9]);
    expect(events, ['job:started-1']);
  });
}
