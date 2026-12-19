import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_kind.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_status.dart';
import 'package:sewlect/features/admin/domain/enums/admin_section.dart';
import 'package:sewlect/features/admin/domain/enums/audit_verdict.dart';
import 'package:sewlect/features/admin/domain/enums/job_unavailable_reason.dart';
import 'package:sewlect/features/admin/domain/enums/model_role.dart';
import 'package:sewlect/features/admin/domain/enums/wear_profile_mode.dart';
import 'package:sewlect/features/admin/domain/models/job_error.dart';
import 'package:sewlect/features/admin/domain/models/job_parameters.dart';
import 'package:sewlect/features/admin/presentation/pages/admin_console_page.dart';
import 'package:sewlect/features/admin/presentation/pages/admin_job_page.dart';
import 'package:sewlect/features/admin/presentation/pages/admin_jobs_page.dart';
import 'package:sewlect/features/admin/presentation/state/admin_labels.dart';
import 'package:sewlect/features/admin/presentation/widgets/console_section.dart';
import 'package:sewlect/features/admin/presentation/widgets/job_card.dart';
import 'package:sewlect/features/admin/presentation/widgets/job_history_row.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_admin.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  late FakeAdminOverviewRepository overview;
  late FakeAdminJobsRepository jobs;
  late FakeAdminModelsRepository models;
  late List<String> events;

  const reason = 'DeepInfra refused the call (402): no balance.';
  final running = testJob(
    itemsPerMinute: 3,
    estimatedFinishAt: DateTime.utc(2026, 12, 6, 12, 20),
  );
  final failed = testJob(
    id: 'job-2',
    kind: AdminJobKind.catalogAudit,
    status: AdminJobStatus.failed,
    errorMessage: reason,
    errors: [
      JobError(
        message: 'The judge returned HTTP 422',
        occurredAt: DateTime.utc(2026, 12, 6, 12, 3),
        subjectId: '15970',
      ),
    ],
  );
  final cleared = testJob(
    id: 'job-3',
    kind: AdminJobKind.clearOutfitCache,
    status: AdminJobStatus.succeeded,
    processed: 100,
  );

  setUp(() {
    overview = FakeAdminOverviewRepository();
    jobs = FakeAdminJobsRepository(jobs: [running, failed, cleared]);
    models = FakeAdminModelsRepository();
    events = [];
  });

  Future<void> pump(
    WidgetTester tester,
    Widget page, {
    Size size = phoneSize,
  }) async {
    tester.view
      ..physicalSize = size * goldenPixelRatio
      ..devicePixelRatio = goldenPixelRatio;
    addTearDown(tester.view.reset);
    final container = await testContainer(
      adminOverview: overview,
      adminJobs: jobs,
      adminModels: models,
    );
    await tester.pumpWidget(
      pageHarness(
        container,
        Scaffold(backgroundColor: Colors.transparent, body: page),
        disableAnimations: true,
      ),
    );
    await settleAssets(tester);
  }

  Finder inSheet(String text) =>
      find.descendant(of: find.byType(SewlectSheet), matching: find.text(text));

  Finder section(AdminSection section) => find.byWidgetPredicate(
    (widget) => widget is ConsoleSection && widget.section == section,
  );

  Finder inSection(AdminSection of, Finder finder) =>
      find.descendant(of: section(of), matching: finder);

  Finder button(AdminSection of, String label) =>
      inSection(of, find.widgetWithText(SewlectButton, label));

  /// The labels of the section's filled buttons: the ones written in white.
  List<String> mainButtons(WidgetTester tester, AdminSection of) {
    final buttons = inSection(of, find.byType(SewlectButton));
    return [
      for (final (index, button)
          in tester.widgetList<SewlectButton>(buttons).indexed)
        if (tester
                .widget<Text>(
                  find
                      .descendant(
                        of: buttons.at(index),
                        matching: find.text(button.label),
                      )
                      .first,
                )
                .style
                ?.color ==
            const SewlectColors().white)
          button.label,
    ];
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await settleAssets(tester);
  }

  /// Nothing resumes until the pop-up is answered.
  Future<void> confirmResume(WidgetTester tester) async {
    expect(jobs.resumed, isEmpty);
    await tester.tap(find.text(testL10n.adminJobResumeConfirm));
    await settleAssets(tester);
  }

  /// Tall enough for the whole console at once.
  const tall = Size(390, 5200);

  Widget console() => AdminConsolePage(
    onBack: () => events.add('back'),
    onOpenJob: (id) => events.add('job:$id'),
    onOpenHistory: (section) => events.add('history:${section.wireTypes}'),
    onOpenAudit: () => events.add('audit'),
  );

  group('console', () {
    testWidgets('has a section per feature, in order', (tester) async {
      await pump(tester, console(), size: tall);

      final tops = [
        for (final value in AdminSection.values)
          tester.getTopLeft(section(value)).dy,
      ];
      expect(tops, [...tops]..sort());
      expect(AdminSection.values, [
        AdminSection.embeddings,
        AdminSection.audit,
        AdminSection.outfitFacts,
        AdminSection.feed,
        AdminSection.stylist,
        AdminSection.users,
      ]);
    });

    testWidgets('each section shows only its own jobs', (tester) async {
      await pump(tester, console(), size: tall);

      expect(
        inSection(AdminSection.embeddings, find.byType(JobCard)),
        findsOneWidget,
      );
      expect(inSection(AdminSection.audit, find.byType(JobCard)), findsNothing);
      for (final (of, ids) in [
        // Its one job is running, so the card shows it instead.
        (AdminSection.embeddings, <String>[]),
        (AdminSection.audit, ['job-2']),
        (AdminSection.outfitFacts, <String>[]),
        (AdminSection.feed, ['job-3']),
        (AdminSection.stylist, <String>[]),
      ]) {
        final rows = tester.widgetList<JobHistoryRow>(
          inSection(of, find.byType(JobHistoryRow)),
        );
        expect([for (final row in rows) row.job.id], ids, reason: of.name);
      }
      expect(jobs.listed, isNot(contains(isEmpty)));
    });

    testWidgets('"Show all" opens the section\'s history', (tester) async {
      await pump(tester, console(), size: tall);

      await tapVisible(
        tester,
        button(AdminSection.audit, testL10n.adminShowAll),
      );

      const types =
          'CATALOG_AUDIT,AUDIT_BULK_APPLY,AUDIT_BULK_RETIRE,AUDIT_PIN_REPAIR';
      expect(events, ['history:$types']);
    });

    testWidgets('restoring ethnic values starts as a dry run', (tester) async {
      await pump(tester, console(), size: tall);

      await tapVisible(
        tester,
        button(
          AdminSection.audit,
          testL10n.jobActionLabel(AdminJobKind.auditPinRepair),
        ),
      );
      expect(
        tester
            .widget<SewlectChip>(
              find.widgetWithText(SewlectChip, testL10n.adminParamDryRun),
            )
            .selected,
        isTrue,
      );
      await tester.tap(find.text(testL10n.adminStartButton));
      await settleAssets(tester);
      await tester.tap(find.text(testL10n.adminJobStartConfirm));
      await settleAssets(tester);

      expect(jobs.started, [
        (AdminJobKind.auditPinRepair, const JobParameters(dryRun: true)),
      ]);
      expect(events, ['job:started-1']);
    });

    testWidgets('the outfit facts show how far the profiling got', (
      tester,
    ) async {
      await pump(tester, console(), size: tall);

      expect(
        inSection(
          AdminSection.outfitFacts,
          find.text(testL10n.adminWearProfiled('12,000', '38,000')),
        ),
        findsOneWidget,
      );
      expect(
        inSection(
          AdminSection.outfitFacts,
          find.text(testL10n.adminWearScope),
        ),
        findsOneWidget,
      );
      expect(
        mainButtons(tester, AdminSection.outfitFacts),
        [testL10n.adminActionWearProfile],
      );
      // The classifier is read only here: shown, never switched.
      expect(
        inSection(AdminSection.outfitFacts, find.byType(SewlectListRow)),
        findsOneWidget,
      );
      expect(
        inSection(AdminSection.outfitFacts, find.byType(SewlectChip)),
        findsNothing,
      );
    });

    testWidgets('the outfit facts say which pieces the count covers', (
      tester,
    ) async {
      await pump(tester, console(), size: tall);

      expect(
        inSection(
          AdminSection.outfitFacts,
          find.text(testL10n.adminWearAuditNote),
        ),
        findsOneWidget,
      );
    });

    testWidgets('the feed section offers re-scoring, then the cache, then '
        'the cleanup', (tester) async {
      await pump(tester, console(), size: tall);

      final labels = [
        for (final kind in [
          AdminJobKind.outfitRescore,
          AdminJobKind.clearOutfitCache,
          AdminJobKind.dropRetiredFeedEntries,
        ])
          testL10n.jobActionLabel(kind),
      ];
      expect(labels, [
        testL10n.adminActionRescore,
        testL10n.adminActionClearCache,
        testL10n.adminActionDropRetired,
      ]);
      final tops = [
        for (final label in labels)
          tester.getTopLeft(button(AdminSection.feed, label)).dy,
      ];
      expect(tops, [...tops]..sort());
      expect(AdminSection.feed.kinds, [
        AdminJobKind.outfitRescore,
        AdminJobKind.clearOutfitCache,
        AdminJobKind.dropRetiredFeedEntries,
      ]);
    });

    testWidgets('re-scoring outfits starts after the pop-up', (tester) async {
      await pump(tester, console(), size: tall);

      await tapVisible(
        tester,
        button(
          AdminSection.feed,
          testL10n.jobActionLabel(AdminJobKind.outfitRescore),
        ),
      );
      await tester.tap(find.text(testL10n.adminStartButton));
      await settleAssets(tester);
      expect(jobs.started, isEmpty);
      await tester.tap(find.text(testL10n.adminJobStartConfirm));
      await settleAssets(tester);

      expect(jobs.started.single.$1, AdminJobKind.outfitRescore);
    });

    testWidgets('once every product is profiled, profiling is not the main '
        'button', (tester) async {
      overview.current = testOverview().copyWith(
        catalog: testOverview().catalog.copyWith(
          wearProfiled: 38000,
          wearProfilable: 38000,
        ),
      );
      await pump(tester, console(), size: tall);

      expect(mainButtons(tester, AdminSection.outfitFacts), isEmpty);
      expect(
        button(AdminSection.outfitFacts, testL10n.adminActionWearProfile),
        findsOneWidget,
      );
    });

    testWidgets('profiling starts with the limit that was typed', (
      tester,
    ) async {
      await pump(tester, console(), size: tall);

      await tapVisible(
        tester,
        button(AdminSection.outfitFacts, testL10n.adminActionWearProfile),
      );
      await tester.enterText(
        find
            .descendant(
              of: find.byType(SewlectSheet),
              matching: find.byType(TextField),
            )
            .first,
        '100',
      );
      await tester.tap(find.text(testL10n.adminStartButton));
      await settleAssets(tester);
      await tester.tap(find.text(testL10n.adminJobStartConfirm));
      await settleAssets(tester);

      expect(jobs.started, [
        (
          AdminJobKind.wearProfile,
          const JobParameters(limit: 100, mode: WearProfileMode.newPieces),
        ),
      ]);
    });

    testWidgets('the Users section is last, idle, and has no job', (
      tester,
    ) async {
      await pump(tester, console(), size: tall);

      expect(
        tester.getTopLeft(section(AdminSection.users)).dy,
        greaterThan(tester.getTopLeft(section(AdminSection.stylist)).dy),
      );
      expect(
        inSection(AdminSection.users, find.text(testL10n.adminSectionIdle)),
        findsOneWidget,
      );
      expect(inSection(AdminSection.users, find.byType(JobCard)), findsNothing);
      expect(
        inSection(AdminSection.users, find.byType(SewlectButton)),
        findsNothing,
      );
      expect(
        inSection(AdminSection.users, find.byType(SewlectTextField)),
        findsOneWidget,
      );
    });

    testWidgets('"Retire in bulk" shows only with Retire findings', (
      tester,
    ) async {
      await pump(tester, console(), size: tall);
      expect(
        button(AdminSection.audit, testL10n.adminJobBulkRetire),
        findsOneWidget,
      );
      expect(find.text(testL10n.adminAuditedScope), findsOneWidget);
    });

    testWidgets('without Retire findings there is no bulk retire', (
      tester,
    ) async {
      overview.current = testOverview().copyWith(
        catalog: testOverview().catalog.copyWith(
          openAudits: const {AuditVerdict.fix: 2},
        ),
      );
      await pump(tester, console(), size: tall);

      expect(
        button(AdminSection.audit, testL10n.adminJobBulkRetire),
        findsNothing,
      );
    });

    testWidgets('an unavailable bulk retire is greyed out', (tester) async {
      final index = jobs.typeInfos.indexWhere(
        (type) => type.kind == AdminJobKind.auditBulkRetire,
      );
      jobs.typeInfos[index] = jobs.typeInfos[index].copyWith(
        available: false,
        unavailableReason: JobUnavailableReason.unknown,
      );
      await pump(tester, console(), size: tall);

      final retire = tester.widget<SewlectButton>(
        button(AdminSection.audit, testL10n.adminJobBulkRetire),
      );
      expect(retire.onPressed, isNull);
    });

    testWidgets('a chip scrolls to its section and is highlighted', (
      tester,
    ) async {
      await pump(tester, console());
      SewlectChip chip(AdminSection of) => tester.widget<SewlectChip>(
        find.byKey(ValueKey('section-chip-${of.name}')),
      );
      expect(chip(AdminSection.embeddings).selected, isTrue);
      final before = tester.getTopLeft(section(AdminSection.audit)).dy;

      await tester.tap(find.byKey(const ValueKey('section-chip-audit')));
      await settleAssets(tester);

      expect(
        tester.getTopLeft(section(AdminSection.audit)).dy,
        lessThan(before),
      );
      expect(chip(AdminSection.audit).selected, isTrue);
      expect(chip(AdminSection.embeddings).selected, isFalse);
    });

    testWidgets('reviewing findings opens the queue', (tester) async {
      await pump(tester, console(), size: tall);

      await tapVisible(tester, find.text(testL10n.adminReviewFindings(158)));

      expect(events, ['audit']);
      expect(
        find.text(testL10n.adminAudited('12,000', '43,000')),
        findsOneWidget,
      );
    });

    testWidgets('an action starts its own type', (tester) async {
      await pump(tester, console(), size: tall);

      await tapVisible(
        tester,
        button(AdminSection.feed, testL10n.adminActionClearCache),
      );
      await tester.tap(find.text(testL10n.adminStartButton));
      await settleAssets(tester);
      expect(jobs.started, isEmpty);
      await tester.tap(find.text(testL10n.adminJobStartConfirm));
      await settleAssets(tester);

      expect(jobs.started.single.$1, AdminJobKind.clearOutfitCache);
      expect(events, ['job:started-1']);
    });

    testWidgets('an unavailable job cannot be started and says why', (
      tester,
    ) async {
      final index = jobs.typeInfos.indexWhere(
        (type) => type.kind == AdminJobKind.catalogAudit,
      );
      jobs.typeInfos[index] = jobs.typeInfos[index].copyWith(
        available: false,
        unavailableReason: JobUnavailableReason.providerNotConfigured,
      );
      await pump(tester, console(), size: tall);

      final start = tester.widget<SewlectButton>(
        button(AdminSection.audit, testL10n.adminStartAudit),
      );
      expect(start.onPressed, isNull);
      expect(find.text(testL10n.adminUnavailableProvider), findsOneWidget);
      expect(
        inSection(
          AdminSection.audit,
          find.text(testL10n.adminSectionUnavailable),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a failed job gives its reason and is resumed', (tester) async {
      await pump(tester, console(), size: tall);

      expect(inSection(AdminSection.audit, find.text(reason)), findsOneWidget);

      await tapVisible(
        tester,
        button(AdminSection.audit, testL10n.adminJobResume),
      );
      await confirmResume(tester);

      expect(jobs.resumed, ['job-2']);
    });

    testWidgets('a running job is cancelled after asking', (tester) async {
      await pump(tester, console(), size: tall);

      await tapVisible(
        tester,
        button(AdminSection.embeddings, testL10n.adminJobCancel),
      );
      expect(jobs.cancelled, isEmpty);

      await tester.tap(inSheet(testL10n.adminJobCancelConfirm));
      await settleAssets(tester);

      expect(jobs.cancelled, ['job-1']);
    });

    testWidgets('when a job fails, only its section reads again, and the card '
        'gives the reason', (tester) async {
      await pump(tester, console(), size: tall);
      jobs.listed.clear();
      final stopped = running.copyWith(
        status: AdminJobStatus.failed,
        errorMessage: reason,
      );
      jobs.jobs[0] = stopped;

      await tester.pump(const Duration(seconds: 2));
      await settleAssets(tester);

      expect(jobs.listed, [AdminSection.embeddings.kinds]);
      expect(
        inSection(
          AdminSection.embeddings,
          find.descendant(
            of: find.byType(JobCard),
            matching: find.text(reason),
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('open findings make reviewing the only main button', (
      tester,
    ) async {
      await pump(tester, console(), size: tall);

      expect(mainButtons(tester, AdminSection.audit), [
        testL10n.adminReviewFindings(158),
      ]);
    });

    testWidgets('with nothing to review, starting an audit is the main one', (
      tester,
    ) async {
      overview.current = testOverview().copyWith(
        catalog: testOverview().catalog.copyWith(openAudits: const {}),
      );
      await pump(tester, console(), size: tall);

      expect(mainButtons(tester, AdminSection.audit), [
        testL10n.adminStartAudit,
      ]);
    });

    testWidgets('a swap that is ready is the only main button', (tester) async {
      jobs.jobs.clear();
      overview.current = testOverview().copyWith(
        models: testModels(shadow: testShadow),
      );
      await pump(tester, console(), size: tall);

      expect(mainButtons(tester, AdminSection.embeddings), [
        testL10n.adminShadowActivate,
      ]);
    });

    testWidgets('the judge with one allowed model is read only', (
      tester,
    ) async {
      await pump(tester, console(), size: tall);

      expect(
        inSection(AdminSection.audit, find.byType(SewlectListRow)),
        findsOneWidget,
      );
    });

    testWidgets('switching the chat model asks first', (tester) async {
      await pump(tester, console(), size: tall);

      await tapVisible(
        tester,
        inSection(
          AdminSection.stylist,
          find.widgetWithText(SewlectChip, 'openai/gpt-oss-20b'),
        ),
      );
      expect(models.selections, isEmpty);

      await tester.tap(inSheet(testL10n.adminModelSwitch));
      await settleAssets(tester);

      expect(models.selections, [(ModelRole.chat, 'openai/gpt-oss-20b')]);
      expect(find.text('meta-llama/Llama-Guard-4-12B'), findsOneWidget);
    });

    testWidgets('a running embedding job holds up the swap', (tester) async {
      overview.current = testOverview().copyWith(
        models: testModels(shadow: testShadow),
      );
      await pump(tester, console(), size: tall);

      final activate = tester.widget<SewlectButton>(
        button(AdminSection.embeddings, testL10n.adminShadowActivate),
      );
      expect(activate.onPressed, isNull);
      expect(find.text(testL10n.adminShadowActivateNeedsJob), findsOneWidget);
    });

    for (final (previous, label) in [
      (false, testL10n.adminShadowActivate),
      (true, testL10n.adminShadowRollBack),
      (false, testL10n.adminShadowDiscard),
    ]) {
      testWidgets('"$label" asks first', (tester) async {
        jobs.jobs.clear();
        overview.current = testOverview().copyWith(
          models: testModels(
            shadow: testShadow.copyWith(previousActive: previous),
          ),
        );
        await pump(tester, console(), size: tall);

        await tapVisible(tester, button(AdminSection.embeddings, label));
        expect(models.activations + models.rollBacks + models.discards, 0);

        await tester.tap(inSheet(label));
        await settleAssets(tester);

        expect(models.activations + models.rollBacks + models.discards, 1);
      });
    }

    testWidgets('golden: top', tags: goldenTag, (tester) async {
      await pump(tester, console());

      await expectScreenGolden('admin_console_top');
    });

    testWidgets('golden: idle sections', tags: goldenTag, (tester) async {
      jobs.jobs
        ..clear()
        ..add(cleared);
      await pump(tester, console(), size: tall);

      await expectScreenGolden('admin_console_idle');
    });

    testWidgets('golden: running, shadow and findings', tags: goldenTag, (
      tester,
    ) async {
      overview.current = testOverview().copyWith(
        models: testModels(
          shadow: testShadow.copyWith(filled: 31000, complete: false),
        ),
      );
      await pump(tester, console(), size: tall);

      await expectScreenGolden('admin_console_running');
    });

    testWidgets('golden: audit unavailable', tags: goldenTag, (tester) async {
      final index = jobs.typeInfos.indexWhere(
        (type) => type.kind == AdminJobKind.catalogAudit,
      );
      jobs.typeInfos[index] = jobs.typeInfos[index].copyWith(
        available: false,
        unavailableReason: JobUnavailableReason.providerNotConfigured,
      );
      await pump(tester, console(), size: tall);

      await expectScreenGolden('admin_console_audit_unavailable');
    });
  });

  group('section history', () {
    Widget page(AdminSection of) => AdminJobsPage(
      section: of,
      onBack: () => events.add('back'),
      onOpenJob: (id) => events.add('job:$id'),
    );

    testWidgets("lists only the section's types, under its name", (
      tester,
    ) async {
      await pump(tester, page(AdminSection.audit));

      // The page's title, and the type of the one job in it.
      expect(
        find.text(testL10n.sectionName(AdminSection.audit)),
        findsNWidgets(2),
      );
      expect(find.byType(JobHistoryRow), findsOneWidget);
      expect(jobs.listed, everyElement(AdminSection.audit.kinds));
    });

    testWidgets('a failed job gives its reason and is resumed', (tester) async {
      await pump(tester, page(AdminSection.audit));

      expect(find.text(reason), findsOneWidget);

      await tapVisible(
        tester,
        find.widgetWithText(SewlectButton, testL10n.adminJobResume),
      );
      await confirmResume(tester);

      expect(jobs.resumed, ['job-2']);
    });

    testWidgets('says so when there are none', (tester) async {
      jobs.jobs.clear();
      await pump(tester, page(AdminSection.feed));

      expect(find.text(testL10n.adminJobsEmpty), findsOneWidget);
    });

    testWidgets('golden: history', tags: goldenTag, (tester) async {
      await pump(tester, page(AdminSection.audit));

      await expectScreenGolden('admin_section_history');
    });
  });

  group('one job', () {
    Widget page(String id) =>
        AdminJobPage(jobId: id, onBack: () => events.add('back'));

    testWidgets('a bulk retire sums up what it did', (tester) async {
      jobs.jobs.add(
        testJob(
          id: 'retire-1',
          kind: AdminJobKind.auditBulkRetire,
          status: AdminJobStatus.succeeded,
          summary: const {'retired': 6, 'skipped': 2},
        ),
      );
      await pump(tester, page('retire-1'));

      expect(find.text(testL10n.adminBulkRetireSummary(6, 2)), findsOneWidget);
    });

    testWidgets('a pin repair dry run says it only counted', (tester) async {
      jobs.jobs.add(
        testJob(
          id: 'pin-1',
          kind: AdminJobKind.auditPinRepair,
          status: AdminJobStatus.succeeded,
          parameters: const JobParameters(dryRun: true),
          summary: const {
            'productsRestored': 41,
            'appliedRowsTrimmed': 3,
            'appliedRowsDismissed': 2,
            'openRowsTrimmed': 4,
            'openRowsDismissed': 1,
          },
        ),
      );
      await pump(tester, page('pin-1'));

      expect(
        find.text(
          testL10n.adminSummaryDryRun(testL10n.adminPinRepairSummary(41, 5, 5)),
        ),
        findsOneWidget,
      );
      await expectScreenGolden('admin_job_pin_repair_dry_run');
    }, tags: goldenTag);

    testWidgets('a real pin repair sums up without the prefix', (tester) async {
      jobs.jobs.add(
        testJob(
          id: 'pin-2',
          kind: AdminJobKind.auditPinRepair,
          status: AdminJobStatus.succeeded,
          parameters: const JobParameters(dryRun: false),
          summary: const {'productsRestored': 41},
        ),
      );
      await pump(tester, page('pin-2'));

      expect(
        find.text(testL10n.adminPinRepairSummary(41, 0, 0)),
        findsOneWidget,
      );
      expect(find.textContaining('Dry run'), findsNothing);
    });

    testWidgets('a wear profile lists how each fact was settled', (
      tester,
    ) async {
      jobs.jobs.add(
        testJob(
          id: 'wear-1',
          kind: AdminJobKind.wearProfile,
          status: AdminJobStatus.succeeded,
          summary: const {
            'profiled': 900,
            'judgeCalls': 120,
            'bySource.warmth.rule': 700,
            'bySource.warmth.keyword': 80,
            'bySource.warmth.judge': 120,
            'bySource.tradition.rule': 900,
          },
        ),
      );
      await pump(tester, page('wear-1'), size: const Size(390, 1200));

      expect(find.text(testL10n.adminWearSummary(900, 120)), findsOneWidget);
      expect(
        find.text(
          testL10n.adminWearSources(testL10n.adminWearWarmth, 700, 80, 120),
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          testL10n.adminWearSources(testL10n.adminWearTradition, 900, 0, 0),
        ),
        findsOneWidget,
      );
      // A fact with no counts has no line.
      expect(
        find.textContaining(testL10n.adminWearFormality),
        findsNothing,
      );
      await expectScreenGolden('admin_job_wear_profile');
    }, tags: goldenTag);

    testWidgets('a re-score lists what it re-scored and skipped', (
      tester,
    ) async {
      jobs.jobs.add(
        testJob(
          id: 'rescore-1',
          kind: AdminJobKind.outfitRescore,
          status: AdminJobStatus.succeeded,
          summary: const {'rescored': 41200, 'skipped': 310},
        ),
      );
      await pump(tester, page('rescore-1'));

      expect(
        find.text(testL10n.jobKindLabel(AdminJobKind.outfitRescore)),
        findsWidgets,
      );
      expect(find.text(testL10n.adminSummaryRescored), findsOneWidget);
      expect(find.text('41200'), findsOneWidget);
      expect(find.text(testL10n.adminSummarySkippedNoFacts), findsOneWidget);
      expect(find.text('310'), findsOneWidget);
      await expectScreenGolden('admin_job_rescore');
    }, tags: goldenTag);

    testWidgets('a feed cleanup lists what it removed and why', (
      tester,
    ) async {
      jobs.jobs.add(
        testJob(
          id: 'clean-1',
          kind: AdminJobKind.dropRetiredFeedEntries,
          status: AdminJobStatus.succeeded,
          summary: const {
            'dropped': 90,
            'droppedRetired': 12,
            'droppedUnprofiled': 8,
            'droppedRuleBreaking': 70,
          },
        ),
      );
      await pump(tester, page('clean-1'));

      for (final (label, count) in [
        (testL10n.adminSummaryRemoved, '90'),
        (testL10n.adminSummaryRetiredPiece, '12'),
        (testL10n.adminSummaryNoWearFacts, '8'),
        (testL10n.adminSummaryBreaksRule, '70'),
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
        expect(find.text(count), findsOneWidget, reason: label);
      }
      await expectScreenGolden('admin_job_feed_cleanup');
    }, tags: goldenTag);

    testWidgets('an older cleanup run lists only what it counted', (
      tester,
    ) async {
      jobs.jobs.add(
        testJob(
          id: 'clean-2',
          kind: AdminJobKind.dropRetiredFeedEntries,
          status: AdminJobStatus.succeeded,
          summary: const {'dropped': 5},
        ),
      );
      await pump(tester, page('clean-2'));

      expect(find.text(testL10n.adminSummaryRemoved), findsOneWidget);
      expect(find.text(testL10n.adminSummaryRetiredPiece), findsNothing);
      expect(find.text(testL10n.adminSummaryNoWearFacts), findsNothing);
      expect(find.text(testL10n.adminSummaryBreaksRule), findsNothing);
    });

    testWidgets('a rules only wear run shows how many facts changed', (
      tester,
    ) async {
      jobs.jobs.add(
        testJob(
          id: 'wear-2',
          kind: AdminJobKind.wearProfile,
          status: AdminJobStatus.succeeded,
          parameters: const JobParameters(mode: WearProfileMode.rulesOnly),
          summary: const {'profiled': 900, 'judgeCalls': 0, 'changed': 37},
        ),
      );
      await pump(tester, page('wear-2'), size: const Size(390, 1200));

      expect(find.text(testL10n.adminSummaryChanged), findsOneWidget);
      expect(find.text('37'), findsOneWidget);
    });

    testWidgets('a wear run that never counted changes shows no zero', (
      tester,
    ) async {
      jobs.jobs.add(
        testJob(
          id: 'wear-3',
          kind: AdminJobKind.wearProfile,
          status: AdminJobStatus.succeeded,
          summary: const {'profiled': 900, 'judgeCalls': 120},
        ),
      );
      await pump(tester, page('wear-3'), size: const Size(390, 1200));

      expect(find.text(testL10n.adminSummaryChanged), findsNothing);
    });

    testWidgets('cancelling asks first', (tester) async {
      await pump(tester, page('job-1'));

      await tapVisible(
        tester,
        find.widgetWithText(SewlectButton, testL10n.adminJobCancel),
      );

      expect(inSheet(testL10n.adminJobCancelTitle), findsOneWidget);
      expect(jobs.cancelled, isEmpty);

      await tester.tap(inSheet(testL10n.adminJobCancelConfirm));
      await settleAssets(tester);

      expect(jobs.cancelled, ['job-1']);
    });

    testWidgets('a failed job shows the reason, errors and Resume', (
      tester,
    ) async {
      await pump(tester, page('job-2'), size: const Size(390, 1500));

      expect(find.text(reason), findsOneWidget);
      expect(find.text('The judge returned HTTP 422'), findsOneWidget);

      await tapVisible(
        tester,
        find.widgetWithText(SewlectButton, testL10n.adminJobResume),
      );
      await confirmResume(tester);

      expect(jobs.resumed, ['job-2']);
    });

    testWidgets('a finished job offers neither', (tester) async {
      await pump(tester, page('job-3'));

      expect(find.text(testL10n.adminJobCancel), findsNothing);
      expect(find.text(testL10n.adminJobResume), findsNothing);
    });

    testWidgets('golden: running', tags: goldenTag, (tester) async {
      await pump(tester, page('job-1'), size: const Size(390, 1500));

      await expectScreenGolden('admin_job_running');
    });

    testWidgets('golden: failed', tags: goldenTag, (tester) async {
      await pump(tester, page('job-2'), size: const Size(390, 1500));

      await expectScreenGolden('admin_job_failed');
    });
  });
}
