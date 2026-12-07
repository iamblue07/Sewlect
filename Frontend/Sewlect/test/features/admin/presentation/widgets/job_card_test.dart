import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_status.dart';
import 'package:sewlect/features/admin/domain/models/admin_job.dart';
import 'package:sewlect/features/admin/presentation/widgets/job_card.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_admin.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  late List<String> events;

  setUp(() => events = []);

  Future<void> pumpCard(WidgetTester tester, AdminJob job) async {
    usePhoneView(tester);
    final container = await testContainer();
    await tester.pumpWidget(
      pageHarness(
        container,
        Scaffold(
          backgroundColor: Colors.transparent,
          body: SingleChildScrollView(
            child: JobCard(
              job: job,
              onOpen: () => events.add('open'),
              onCancel: () => events.add('cancel'),
              onResume: () => events.add('resume'),
            ),
          ),
        ),
        disableAnimations: true,
      ),
    );
    await settleAssets(tester);
  }

  Finder button(String label) => find.widgetWithText(SewlectButton, label);

  group('the rate', () {
    test('has no decimals from ten a minute up', () {
      final caption = JobCaptions.pace(
        testL10n,
        testJob(itemsPerMinute: 420.4),
      );

      expect(caption, testL10n.adminJobRate('420'));
      expect(caption, '420 a minute');
    });

    test('has one decimal below ten a minute', () {
      final caption = JobCaptions.pace(testL10n, testJob(itemsPerMinute: 3));

      expect(caption, '3.0 a minute');
    });
  });

  group('actions', () {
    const cases = {
      AdminJobStatus.queued: (resume: false, cancel: true),
      AdminJobStatus.running: (resume: false, cancel: true),
      AdminJobStatus.cancelling: (resume: false, cancel: false),
      AdminJobStatus.interrupted: (resume: true, cancel: true),
      AdminJobStatus.failed: (resume: true, cancel: false),
      AdminJobStatus.succeeded: (resume: false, cancel: false),
      AdminJobStatus.cancelled: (resume: false, cancel: false),
    };

    for (final MapEntry(key: status, value: offered) in cases.entries) {
      testWidgets('of a ${status.name} job', (tester) async {
        await pumpCard(tester, testJob(status: status));

        expect(
          button(testL10n.adminJobResume),
          offered.resume ? findsOneWidget : findsNothing,
        );
        expect(
          button(testL10n.adminJobCancel),
          offered.cancel ? findsOneWidget : findsNothing,
        );
      });
    }

    testWidgets('resume is the main one', (tester) async {
      await pumpCard(tester, testJob(status: AdminJobStatus.interrupted));

      final resume = tester.widget<SewlectButton>(
        button(testL10n.adminJobResume),
      );
      expect(resume.hapticAction, SewlectHapticAction.apply);

      await tester.tap(button(testL10n.adminJobResume));

      expect(events, ['resume']);
    });
  });

  group('the time line', () {
    final stopped = DateTime.utc(2026, 12, 6, 12, 30);

    String time(DateTime value) =>
        DateFormat.MMMd().add_Hm().format(value.toLocal());

    testWidgets('an interrupted job stopped at its last progress', (
      tester,
    ) async {
      await pumpCard(
        tester,
        testJob(status: AdminJobStatus.interrupted)
            .copyWith(finishedAt: null, lastProgressAt: stopped),
      );

      expect(
        find.text(testL10n.adminJobStoppedAt(time(stopped))),
        findsOneWidget,
      );
    });

    testWidgets('a failed job says when and why', (tester) async {
      await pumpCard(
        tester,
        testJob(status: AdminJobStatus.failed)
            .copyWith(finishedAt: stopped, errorMessage: 'The model is gone'),
      );

      expect(
        find.text(testL10n.adminJobFailedAt(time(stopped))),
        findsOneWidget,
      );
      expect(tester.widget<Text>(find.text('The model is gone')).maxLines, 2);
    });

    testWidgets('only a job that ran its course finished', (tester) async {
      await pumpCard(
        tester,
        testJob(status: AdminJobStatus.cancelled).copyWith(finishedAt: stopped),
      );

      expect(
        find.text(testL10n.adminJobFinishedAt(time(stopped))),
        findsOneWidget,
      );
    });
  });
}
