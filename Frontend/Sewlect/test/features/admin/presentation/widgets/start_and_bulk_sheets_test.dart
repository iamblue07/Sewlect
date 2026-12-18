import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_kind.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_status.dart';
import 'package:sewlect/features/admin/domain/models/catalog_audit.dart';
import 'package:sewlect/features/admin/domain/models/job_parameters.dart';
import 'package:sewlect/features/admin/presentation/state/admin_labels.dart';
import 'package:sewlect/features/admin/presentation/widgets/bulk_apply_sheet.dart';
import 'package:sewlect/features/admin/presentation/widgets/bulk_retire_sheet.dart';
import 'package:sewlect/features/admin/presentation/widgets/start_job_sheet.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_admin.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  late FakeAdminJobsRepository jobs;
  late FakeAdminAuditRepository audits;
  String? opened;

  setUp(() {
    jobs = FakeAdminJobsRepository();
    audits = FakeAdminAuditRepository();
    opened = null;
  });

  Future<void> pumpSheet(
    WidgetTester tester,
    Future<String?> Function(BuildContext context) open,
  ) async {
    usePhoneView(tester);
    final container = await testContainer(adminJobs: jobs, adminAudit: audits);
    await tester.pumpWidget(
      pageHarness(
        container,
        Scaffold(
          backgroundColor: Colors.transparent,
          body: Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () async => opened = await open(context),
                child: const Text('open'),
              ),
            ),
          ),
        ),
        disableAnimations: true,
      ),
    );
    await settleAssets(tester);
    await tester.tap(find.text('open'));
    await settleAssets(tester);
  }

  Finder inSheet(String text) =>
      find.descendant(of: find.byType(SewlectSheet), matching: find.text(text));

  Future<void> confirm(WidgetTester tester) async {
    await tester.tap(find.text(testL10n.adminJobStartConfirm));
    await settleAssets(tester);
  }

  /// Presses Start and says yes to the pop-up, if one opens.
  Future<void> start(WidgetTester tester) async {
    await tester.tap(find.text(testL10n.adminStartButton));
    await settleAssets(tester);
    if (find.text(testL10n.adminJobStartConfirm).evaluate().isNotEmpty) {
      await confirm(tester);
    }
  }

  group('start sheet', () {
    Future<void> openStart(WidgetTester tester, {required AdminJobKind kind}) =>
        pumpSheet(tester, (context) => showStartJobSheet(context, kind: kind));

    testWidgets("has no type picker, only that type's parameters", (
      tester,
    ) async {
      await openStart(tester, kind: AdminJobKind.embedMissing);

      expect(
        find.widgetWithText(
          SewlectChip,
          testL10n.jobKindLabel(AdminJobKind.catalogAudit),
        ),
        findsNothing,
      );
      expect(inSheet(testL10n.adminParamLimit), findsOneWidget);
      expect(inSheet(testL10n.adminParamThresholds), findsNothing);
      expect(inSheet(testL10n.adminParamReaudit), findsNothing);
      expect(inSheet(testL10n.adminParamMinConfidence), findsNothing);
    });

    testWidgets('the re-audit warning changes colour when on', (tester) async {
      await openStart(tester, kind: AdminJobKind.catalogAudit);
      Color? noteColor() => tester
          .widget<Text>(inSheet(testL10n.adminParamReauditNote))
          .style
          ?.color;
      final off = noteColor();

      await tester.ensureVisible(inSheet(testL10n.adminParamReauditNote));
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(SewlectChip, testL10n.adminParamReaudit),
      );
      await tester.pumpAndSettle();

      expect(noteColor(), isNot(off));
    });

    testWidgets('golden: audit sheet', tags: goldenTag, (tester) async {
      await openStart(tester, kind: AdminJobKind.catalogAudit);
      await tester.ensureVisible(inSheet(testL10n.adminParamReauditNote));
      await tester.pumpAndSettle();

      await expectScreenGolden('admin_start_audit_reaudit_off');

      await tester.tap(
        find.widgetWithText(SewlectChip, testL10n.adminParamReaudit),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(inSheet(testL10n.adminParamReauditNote));
      await tester.pumpAndSettle();

      await expectScreenGolden('admin_start_audit_reaudit_on');
    });

    testWidgets('picking an embedding model starts nothing', (tester) async {
      await openStart(tester, kind: AdminJobKind.reembedAll);

      // The other model, the live one again, and once more the same one.
      for (final model in [
        'Qwen/Qwen3-Embedding-8B',
        'Qwen/Qwen3-Embedding-4B',
        'Qwen/Qwen3-Embedding-4B',
      ]) {
        await tester.tap(find.widgetWithText(SewlectChip, model));
        await settleAssets(tester);
      }

      expect(jobs.started, isEmpty);
      expect(find.text(testL10n.adminJobStartConfirm), findsNothing);
    });

    testWidgets('Start asks first, and cancelling starts nothing', (
      tester,
    ) async {
      await openStart(tester, kind: AdminJobKind.reembedAll);
      await tester.tap(
        find.widgetWithText(SewlectChip, 'Qwen/Qwen3-Embedding-8B'),
      );
      await settleAssets(tester);
      await tester.tap(find.text(testL10n.adminStartButton));
      await settleAssets(tester);

      expect(
        find.text(testL10n.adminJobStartReembedBody('Qwen/Qwen3-Embedding-8B')),
        findsOneWidget,
      );
      expect(jobs.started, isEmpty);

      // The pop-up's Cancel is on top of the sheet's.
      await tester.tap(find.text(testL10n.adminCancel).last);
      await settleAssets(tester);

      expect(jobs.started, isEmpty);
      expect(find.text(testL10n.adminStartButton), findsOneWidget);
    });

    testWidgets('starts the job with only what the type accepts', (
      tester,
    ) async {
      await openStart(tester, kind: AdminJobKind.embedMissing);
      await tester.enterText(find.byType(TextField).first, '50');

      await start(tester);

      expect(jobs.started, [
        (AdminJobKind.embedMissing, const JobParameters(limit: 50)),
      ]);
      expect(opened, 'started-1');
    });

    testWidgets('sends only the thresholds that were filled in', (
      tester,
    ) async {
      await openStart(tester, kind: AdminJobKind.catalogAudit);
      final fields = find.byType(TextField);
      // The limit comes first, then one field per check.
      await tester.enterText(fields.at(2), '0.7');

      await start(tester);

      expect(jobs.started.single.$1, AdminJobKind.catalogAudit);
      expect(jobs.started.single.$2.thresholds, {'name': 0.7});
      expect(jobs.started.single.$2.reaudit, isNull);
    });

    testWidgets('a threshold outside 0 to 1 is not sent', (tester) async {
      await openStart(tester, kind: AdminJobKind.catalogAudit);
      await tester.enterText(find.byType(TextField).at(2), '1.5');

      await start(tester);

      expect(jobs.started, isEmpty);
      expect(inSheet(testL10n.adminParamThresholdInvalid), findsOneWidget);
    });

    testWidgets('audit again is sent only when switched on', (tester) async {
      await openStart(tester, kind: AdminJobKind.catalogAudit);
      final reaudit = find.widgetWithText(
        SewlectChip,
        testL10n.adminParamReaudit,
      );
      await tester.ensureVisible(reaudit);
      await tester.pumpAndSettle();
      await tester.tap(reaudit);
      await tester.pumpAndSettle();

      await start(tester);

      expect(jobs.started.single.$2.reaudit, isTrue);
    });

    Finder chip(String label) => find.widgetWithText(SewlectChip, label);

    testWidgets('the pin repair starts as a dry run', (tester) async {
      await openStart(tester, kind: AdminJobKind.auditPinRepair);

      expect(inSheet(testL10n.adminParamLimit), findsNothing);
      expect(
        tester.widget<SewlectChip>(chip(testL10n.adminParamDryRun)).selected,
        isTrue,
      );
      await expectScreenGolden('admin_start_pin_repair');

      await tester.tap(find.text(testL10n.adminStartButton));
      await settleAssets(tester);
      expect(find.text(testL10n.adminJobStartPinRepairDryBody), findsOneWidget);
      await confirm(tester);

      expect(jobs.started, [
        (AdminJobKind.auditPinRepair, const JobParameters(dryRun: true)),
      ]);
    }, tags: goldenTag);

    testWidgets('switching the dry run off changes the warning', (
      tester,
    ) async {
      await openStart(tester, kind: AdminJobKind.auditPinRepair);
      await tester.tap(chip(testL10n.adminParamDryRun));
      await tester.pumpAndSettle();

      await tester.tap(find.text(testL10n.adminStartButton));
      await settleAssets(tester);
      expect(find.text(testL10n.adminJobStartPinRepairBody), findsOneWidget);
      await confirm(tester);

      expect(jobs.started.single.$2.dryRun, isFalse);
    });

    testWidgets('the wear profile sends the limit, and again only when on', (
      tester,
    ) async {
      await openStart(tester, kind: AdminJobKind.wearProfile);
      expect(inSheet(testL10n.adminParamDryRun), findsNothing);
      await expectScreenGolden('admin_start_wear_profile');
      await tester.enterText(find.byType(TextField).first, '50');

      await start(tester);

      expect(jobs.started, [
        (AdminJobKind.wearProfile, const JobParameters(limit: 50)),
      ]);
    }, tags: goldenTag);

    testWidgets('profiling again turns its note red and is sent', (
      tester,
    ) async {
      await openStart(tester, kind: AdminJobKind.wearProfile);
      Color? noteColor() => tester
          .widget<Text>(inSheet(testL10n.adminParamReprofileNote))
          .style
          ?.color;
      final off = noteColor();

      await tester.ensureVisible(chip(testL10n.adminParamReprofile));
      await tester.pumpAndSettle();
      await tester.tap(chip(testL10n.adminParamReprofile));
      await tester.pumpAndSettle();
      expect(noteColor(), isNot(off));
      await expectScreenGolden('admin_start_wear_profile_again');

      await start(tester);

      expect(jobs.started.single.$2.reprofile, isTrue);
    }, tags: goldenTag);

    testWidgets('a conflict names the job in the way and opens it', (
      tester,
    ) async {
      jobs
        ..jobs.add(testJob(id: 'running-1', kind: AdminJobKind.reembedAll))
        ..startFailure = const AppFailure.conflict();
      await openStart(tester, kind: AdminJobKind.embedMissing);

      await start(tester);

      expect(
        inSheet(
          testL10n.adminConflictNamed(
            testL10n.jobKindLabel(AdminJobKind.reembedAll),
          ),
        ),
        findsOneWidget,
      );
      expect(jobs.started, isEmpty);

      await tester.tap(find.text(testL10n.adminConflictOpen));
      await settleAssets(tester);

      expect(opened, 'running-1');
    });

    testWidgets('a conflict with nothing found says another job runs', (
      tester,
    ) async {
      jobs.startFailure = const AppFailure.conflict();
      await openStart(tester, kind: AdminJobKind.embedMissing);

      await start(tester);

      expect(inSheet(testL10n.adminConflict), findsOneWidget);
      expect(find.text(testL10n.adminConflictOpen), findsNothing);
    });

    testWidgets('a conflict ignores a finished job in the same group', (
      tester,
    ) async {
      jobs
        ..jobs.add(testJob(id: 'done-1', status: AdminJobStatus.succeeded))
        ..startFailure = const AppFailure.conflict();
      await openStart(tester, kind: AdminJobKind.embedMissing);

      await start(tester);

      expect(inSheet(testL10n.adminConflict), findsOneWidget);
    });

    testWidgets("a refusal shows the server's message", (tester) async {
      jobs.startFailure = const AppFailure.unavailable(
        message: 'Its AI provider is not configured',
      );
      await openStart(tester, kind: AdminJobKind.catalogAudit);

      await start(tester);

      expect(inSheet('Its AI provider is not configured'), findsOneWidget);
    });

    testWidgets('an unavailable server says to try again soon', (tester) async {
      jobs.startFailure = const AppFailure.unavailable();
      await openStart(tester, kind: AdminJobKind.embedMissing);

      await start(tester);

      expect(inSheet(testL10n.adminUnavailable), findsOneWidget);
      expect(jobs.started, isEmpty);
    });
  });

  group('bulk retire sheet', () {
    Future<void> openRetire(WidgetTester tester) =>
        pumpSheet(tester, showBulkRetireSheet);

    SewlectButton retireButton(WidgetTester tester, int count) =>
        tester.widget<SewlectButton>(
          find.widgetWithText(
            SewlectButton,
            testL10n.adminBulkRetireButton(count),
          ),
        );

    testWidgets('previews at 20% and follows the slider once it rests', (
      tester,
    ) async {
      audits.retireCount = (score) => (score * 100).round();
      await openRetire(tester);
      expect(audits.retirePreviews, [0.2]);
      expect(inSheet(testL10n.adminBulkRetireCount(20)), findsOneWidget);

      tester.widget<SewlectTapeSlider>(find.byType(SewlectTapeSlider))
        ..onChanged(6)
        ..onChanged(7);
      await tester.pump();
      expect(audits.retirePreviews, [0.2]);
      expect(retireButton(tester, 20).onPressed, isNull);

      await tester.pump(BulkRetireSheet.debounce);
      await settleAssets(tester);

      expect(audits.retirePreviews, [0.2, 0.35]);
      expect(inSheet(testL10n.adminBulkRetireCount(35)), findsOneWidget);
    });

    testWidgets('cannot retire when nothing scores that low', (tester) async {
      audits.retireCount = (_) => 0;
      await openRetire(tester);

      expect(inSheet(testL10n.adminBulkRetireNone), findsOneWidget);
      expect(retireButton(tester, 0).onPressed, isNull);
    });

    testWidgets('asks first, then sends the maximum score', (tester) async {
      await openRetire(tester);

      await tester.tap(find.text(testL10n.adminBulkRetireButton(8)));
      await settleAssets(tester);
      expect(jobs.started, isEmpty);
      await confirm(tester);

      expect(jobs.started, [
        (AdminJobKind.auditBulkRetire, const JobParameters(maxScore: 0.2)),
      ]);
      expect(opened, 'started-1');
    });

    testWidgets('golden: with a count', tags: goldenTag, (tester) async {
      await openRetire(tester);

      await expectScreenGolden('admin_bulk_retire_sheet');
    });

    testWidgets('golden: with none', tags: goldenTag, (tester) async {
      audits.retireCount = (_) => 0;
      await openRetire(tester);

      await expectScreenGolden('admin_bulk_retire_sheet_none');
    });
  });

  group('bulk apply sheet', () {
    Future<void> openBulk(WidgetTester tester) =>
        pumpSheet(tester, showBulkApplySheet);

    testWidgets('shows what the confidence would take', (tester) async {
      await openBulk(tester);

      expect(audits.previews, [0.9]);
      expect(inSheet(testL10n.adminBulkCounts(40, 55)), findsOneWidget);
      expect(inSheet(testL10n.adminBulkApply(40)), findsOneWidget);
    });

    testWidgets('starts the job at the previewed confidence', (tester) async {
      await openBulk(tester);

      await tester.tap(find.text(testL10n.adminBulkApply(40)));
      await settleAssets(tester);
      expect(jobs.started, isEmpty);
      await confirm(tester);

      expect(jobs.started, [
        (AdminJobKind.auditBulkApply, const JobParameters(minConfidence: 0.9)),
      ]);
      expect(opened, 'started-1');
    });

    testWidgets('cannot apply when nothing reaches the confidence', (
      tester,
    ) async {
      audits.preview = const BulkPreview(
        minConfidence: 0.9,
        audits: 0,
        changes: 0,
      );
      await openBulk(tester);

      expect(inSheet(testL10n.adminBulkNone), findsOneWidget);
      final button = tester.widget<SewlectButton>(
        find.widgetWithText(SewlectButton, testL10n.adminBulkApply(0)),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('golden: bulk apply sheet', tags: goldenTag, (tester) async {
      await openBulk(tester);

      await expectScreenGolden('admin_bulk_apply_sheet');
    });

    testWidgets('a conflict is explained in the sheet', (tester) async {
      jobs
        ..jobs.add(
          testJob(
            id: 'audit-running',
            kind: AdminJobKind.catalogAudit,
            conflictGroup: 'audit',
          ),
        )
        ..startFailure = const AppFailure.conflict();
      await openBulk(tester);

      await tester.tap(find.text(testL10n.adminBulkApply(40)));
      await settleAssets(tester);
      await confirm(tester);

      expect(
        inSheet(
          testL10n.adminConflictNamed(
            testL10n.jobKindLabel(AdminJobKind.catalogAudit),
          ),
        ),
        findsOneWidget,
      );
      expect(opened, isNull);
    });
  });
}
