import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_kind.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_status.dart';
import 'package:sewlect/features/admin/domain/enums/model_role.dart';
import 'package:sewlect/features/admin/domain/models/job_error.dart';
import 'package:sewlect/features/admin/domain/models/job_parameters.dart';
import 'package:sewlect/features/admin/presentation/pages/admin_job_page.dart';
import 'package:sewlect/features/admin/presentation/pages/admin_jobs_page.dart';
import 'package:sewlect/features/admin/presentation/pages/admin_models_page.dart';
import 'package:sewlect/features/admin/presentation/pages/admin_overview_page.dart';
import 'package:sewlect/features/admin/presentation/state/admin_labels.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_admin.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  late FakeAdminOverviewRepository overview;
  late FakeAdminJobsRepository jobs;
  late FakeAdminModelsRepository models;
  late List<String> events;

  final running = testJob(
    itemsPerMinute: 3,
    estimatedFinishAt: DateTime.utc(2026, 12, 6, 12, 20),
  );
  final interrupted = testJob(
    id: 'job-2',
    kind: AdminJobKind.reembedAll,
    status: AdminJobStatus.interrupted,
    processed: 12000,
    total: 44000,
    attempt: 2,
    parameters: const JobParameters(model: 'embed-v3'),
    errors: [
      JobError(
        message: 'Embedding service timed out',
        occurredAt: DateTime.utc(2026, 12, 6, 12, 3),
        subjectId: '15970',
      ),
    ],
  );

  setUp(() {
    overview = FakeAdminOverviewRepository();
    jobs = FakeAdminJobsRepository(jobs: [running, interrupted]);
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

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await settleAssets(tester);
  }

  const tall = Size(390, 1500);

  group('overview', () {
    Widget page() => AdminOverviewPage(
      onBack: () => events.add('back'),
      onOpenJobs: () => events.add('jobs'),
      onOpenJob: (id) => events.add('job:$id'),
      onOpenModels: () => events.add('models'),
      onOpenAudit: () => events.add('audit'),
    );

    testWidgets('shows the catalog, the models and the system', (tester) async {
      await pump(tester, page(), size: tall);

      expect(find.text(testL10n.adminNoRunningJobs), findsOneWidget);
      expect(find.text(testL10n.adminCatalogHeading), findsOneWidget);
      expect(find.text(testL10n.adminModelsHeading), findsOneWidget);
      expect(find.text(testL10n.adminRedisUp), findsOneWidget);
      expect(find.text(testL10n.adminDatabaseSize('512')), findsOneWidget);
      expect(find.text(testL10n.adminReviewFlagged(158)), findsOneWidget);
    });

    testWidgets('opens the pages it links to', (tester) async {
      await pump(tester, page(), size: tall);

      await tapVisible(tester, find.text(testL10n.adminReviewFlagged(158)));
      await tapVisible(tester, find.text(testL10n.adminOpenModels));
      await tapVisible(tester, find.text(testL10n.adminSeeJobs));

      expect(events, ['audit', 'models', 'jobs']);
    });

    testWidgets('a quick action opens the start sheet for its type', (
      tester,
    ) async {
      await pump(tester, page(), size: tall);

      await tapVisible(
        tester,
        find.text(testL10n.adminActionEmbedMissing('320')),
      );
      await tester.tap(find.text(testL10n.adminStartButton));
      await settleAssets(tester);

      expect(jobs.started.single.$1, AdminJobKind.embedMissing);
      expect(events, ['job:started-1']);
    });

    testWidgets('a running job can be opened and cancelled after asking', (
      tester,
    ) async {
      overview.current = testOverview(jobs: [running]);
      await pump(tester, page(), size: tall);

      expect(find.text(testL10n.adminNoRunningJobs), findsNothing);

      await tapVisible(
        tester,
        find.widgetWithText(SewlectButton, testL10n.adminJobCancel),
      );

      expect(inSheet(testL10n.adminJobCancelTitle), findsOneWidget);
      expect(jobs.cancelled, isEmpty);

      await tester.tap(inSheet(testL10n.adminJobKeep));
      await settleAssets(tester);

      expect(jobs.cancelled, isEmpty);

      await tapVisible(
        tester,
        find.widgetWithText(SewlectButton, testL10n.adminJobCancel),
      );
      await tester.tap(inSheet(testL10n.adminJobCancelConfirm));
      await settleAssets(tester);

      expect(jobs.cancelled, ['job-1']);
    });

    testWidgets('an interrupted job is resumed from its card', (tester) async {
      overview.current = testOverview(jobs: [interrupted]);
      await pump(tester, page(), size: tall);

      expect(
        find.widgetWithText(SewlectButton, testL10n.adminJobCancel),
        findsOneWidget,
      );

      await tapVisible(
        tester,
        find.widgetWithText(SewlectButton, testL10n.adminJobResume),
      );

      expect(jobs.resumed, ['job-2']);
    });

    testWidgets('golden: no running jobs', tags: goldenTag, (tester) async {
      await pump(tester, page(), size: tall);

      await expectScreenGolden('admin_overview_idle');
    });

    testWidgets('golden: with running jobs', tags: goldenTag, (tester) async {
      overview.current = testOverview(jobs: [running, interrupted]);
      await pump(tester, page(), size: tall);

      await expectScreenGolden('admin_overview_running');
    });
  });

  group('jobs', () {
    Widget page() => AdminJobsPage(
      onBack: () => events.add('back'),
      onOpenJob: (id) => events.add('job:$id'),
    );

    testWidgets('lists what is active apart from the history', (tester) async {
      jobs.jobs.add(
        testJob(id: 'job-3', status: AdminJobStatus.succeeded, processed: 100),
      );
      await pump(tester, page(), size: tall);

      expect(find.text(testL10n.adminJobsActive), findsOneWidget);
      expect(find.text(testL10n.adminJobsHistory), findsOneWidget);
      expect(
        find.text(testL10n.jobKindLabel(AdminJobKind.embedMissing)),
        findsNWidgets(2),
      );
    });

    testWidgets('a failed job is resumed from the history', (tester) async {
      jobs.jobs
        ..clear()
        ..add(testJob(id: 'job-4', status: AdminJobStatus.failed));
      await pump(tester, page(), size: tall);

      expect(find.text(testL10n.adminJobCancel), findsNothing);

      await tapVisible(
        tester,
        find.widgetWithText(SewlectButton, testL10n.adminJobResume),
      );

      expect(jobs.resumed, ['job-4']);
    });

    testWidgets('says so when there are none', (tester) async {
      jobs.jobs.clear();
      await pump(tester, page());

      expect(find.text(testL10n.adminJobsEmpty), findsOneWidget);
    });

    testWidgets('a started job is opened', (tester) async {
      await pump(tester, page());

      await tester.tap(
        find.byWidgetPredicate(
          (widget) =>
              widget is SewlectIconButton &&
              widget.semanticLabel == testL10n.adminJobNew,
        ),
      );
      await settleAssets(tester);
      await tester.tap(find.text(testL10n.adminStartButton));
      await settleAssets(tester);

      expect(events, ['job:started-1']);
    });
  });

  group('one job', () {
    Widget page(String id) =>
        AdminJobPage(jobId: id, onBack: () => events.add('back'));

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

    testWidgets('an interrupted job can be resumed or cancelled', (
      tester,
    ) async {
      await pump(tester, page('job-2'));

      expect(
        find.widgetWithText(SewlectButton, testL10n.adminJobCancel),
        findsOneWidget,
      );

      await tapVisible(
        tester,
        find.widgetWithText(SewlectButton, testL10n.adminJobResume),
      );

      expect(jobs.resumed, ['job-2']);
    });

    testWidgets('a finished job offers neither', (tester) async {
      jobs.jobs.add(
        testJob(id: 'job-3', status: AdminJobStatus.succeeded, processed: 100),
      );
      await pump(tester, page('job-3'));

      expect(find.text(testL10n.adminJobCancel), findsNothing);
      expect(find.text(testL10n.adminJobResume), findsNothing);
    });

    testWidgets('shows the latest errors', (tester) async {
      await pump(tester, page('job-2'), size: tall);

      expect(find.text('Embedding service timed out'), findsOneWidget);
    });

    testWidgets('golden: running', tags: goldenTag, (tester) async {
      await pump(tester, page('job-1'), size: tall);

      await expectScreenGolden('admin_job_running');
    });

    testWidgets('golden: interrupted', tags: goldenTag, (tester) async {
      await pump(tester, page('job-2'), size: tall);

      await expectScreenGolden('admin_job_interrupted');
    });
  });

  group('models', () {
    Widget page() => AdminModelsPage(
      onBack: () => events.add('back'),
      onOpenJob: (id) => events.add('job:$id'),
    );

    testWidgets('switching the chat model asks first', (tester) async {
      await pump(tester, page(), size: tall);

      await tester.tap(find.widgetWithText(SewlectChip, 'qwen3:8b').first);
      await settleAssets(tester);

      expect(
        inSheet(
          testL10n.adminModelSwitchTitle(
            testL10n.modelRoleLabel(ModelRole.chat),
          ),
        ),
        findsOneWidget,
      );
      expect(models.selections, isEmpty);

      await tester.tap(inSheet(testL10n.adminModelSwitch));
      await settleAssets(tester);

      expect(models.selections, [(ModelRole.chat, 'qwen3:8b')]);
    });

    testWidgets('backing out of a switch changes nothing', (tester) async {
      await pump(tester, page(), size: tall);

      await tester.tap(find.widgetWithText(SewlectChip, 'qwen3:8b').first);
      await settleAssets(tester);
      await tester.tap(inSheet(testL10n.adminCancel));
      await settleAssets(tester);

      expect(models.selections, isEmpty);
    });

    testWidgets('the guard model is shown but cannot be changed', (
      tester,
    ) async {
      await pump(tester, page(), size: tall);

      expect(find.text('guard-1b'), findsOneWidget);
      expect(find.text(testL10n.adminModelsServerSet), findsOneWidget);
    });

    testWidgets('activation needs a complete shadow and a confirmation', (
      tester,
    ) async {
      models.current = testModels(
        shadow: testShadow.copyWith(complete: false, filled: 100),
      );
      await pump(tester, page(), size: tall);

      final disabled = tester.widget<SewlectButton>(
        find.widgetWithText(SewlectButton, testL10n.adminShadowActivate),
      );
      expect(disabled.onPressed, isNull);
      expect(
        find.text(testL10n.adminShadowActivateNeedsFill('44,000')),
        findsOneWidget,
      );
    });

    testWidgets('a filled shadow waits for its index', (tester) async {
      models.current = testModels(
        shadow: testShadow.copyWith(complete: false, indexReady: false),
      );
      await pump(tester, page(), size: tall);

      expect(find.text(testL10n.adminShadowActivateNeedsIndex), findsOneWidget);
    });

    testWidgets('a running embedding job holds up the swap', (tester) async {
      models.current = testModels(shadow: testShadow);
      jobs.jobs
        ..clear()
        ..add(running);
      await pump(tester, page(), size: tall);

      final button = tester.widget<SewlectButton>(
        find.widgetWithText(SewlectButton, testL10n.adminShadowActivate),
      );
      expect(button.onPressed, isNull);
      expect(find.text(testL10n.adminShadowActivateNeedsJob), findsOneWidget);
    });

    testWidgets('a roll back that cannot run yet says why', (tester) async {
      models.current = testModels(
        shadow: testShadow.copyWith(
          previousActive: true,
          complete: false,
          filled: 100,
        ),
      );
      jobs.jobs.clear();
      await pump(tester, page(), size: tall);

      final button = tester.widget<SewlectButton>(
        find.widgetWithText(SewlectButton, testL10n.adminShadowRollBack),
      );
      expect(button.onPressed, isNull);
      expect(
        find.text(testL10n.adminShadowRollBackNeedsFill('44,000')),
        findsOneWidget,
      );
    });

    testWidgets('a complete shadow is activated after asking', (tester) async {
      models.current = testModels(shadow: testShadow);
      jobs.jobs.clear();
      await pump(tester, page(), size: tall);

      await tapVisible(
        tester,
        find.widgetWithText(SewlectButton, testL10n.adminShadowActivate),
      );

      expect(
        inSheet(testL10n.adminShadowActivateTitle('embed-v3')),
        findsOneWidget,
      );
      expect(models.activations, 0);

      await tester.tap(inSheet(testL10n.adminShadowActivate));
      await settleAssets(tester);

      expect(models.activations, 1);
    });

    testWidgets('rolling back asks first', (tester) async {
      models.current = testModels(
        shadow: testShadow.copyWith(previousActive: true),
      );
      jobs.jobs.clear();
      await pump(tester, page(), size: tall);

      await tapVisible(
        tester,
        find.widgetWithText(SewlectButton, testL10n.adminShadowRollBack),
      );

      expect(inSheet(testL10n.adminShadowRollBackTitle), findsOneWidget);
      expect(models.rollBacks, 0);

      await tester.tap(inSheet(testL10n.adminShadowRollBack));
      await settleAssets(tester);

      expect(models.rollBacks, 1);
    });

    testWidgets('discarding the shadow asks first', (tester) async {
      models.current = testModels(shadow: testShadow);
      await pump(tester, page(), size: tall);

      await tapVisible(
        tester,
        find.widgetWithText(SewlectButton, testL10n.adminShadowDiscard),
      );

      expect(inSheet(testL10n.adminShadowDiscardTitle), findsOneWidget);
      expect(models.discards, 0);

      await tester.tap(inSheet(testL10n.adminShadowDiscard));
      await settleAssets(tester);

      expect(models.discards, 1);
    });

    testWidgets('golden: with a shadow', tags: goldenTag, (tester) async {
      models.current = testModels(
        shadow: testShadow.copyWith(filled: 31000, complete: false),
      );
      await pump(tester, page(), size: tall);

      await expectScreenGolden('admin_models_shadow');
    });
  });
}
