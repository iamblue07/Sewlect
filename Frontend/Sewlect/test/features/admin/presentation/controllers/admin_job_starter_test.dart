import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_kind.dart';
import 'package:sewlect/features/admin/domain/models/job_parameters.dart';
import 'package:sewlect/features/admin/domain/models/job_type_info.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_job_starter.dart';
import 'package:sewlect/features/admin/presentation/state/start_outcome.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_admin.dart';

void main() {
  late FakeAdminJobsRepository jobs;
  late ProviderContainer container;

  Future<StartOutcome> startKind(AdminJobKind kind, JobParameters parameters) =>
      container
          .read(adminJobStarterProvider.notifier)
          .startKind(kind, parameters);

  Future<void> open() async {
    container = await testContainer(adminJobs: jobs)
      ..listen(adminJobStarterProvider, (_, _) {});
  }

  setUp(() => jobs = FakeAdminJobsRepository());

  test('starts a kind the server offers', () async {
    await open();

    final outcome = await startKind(
      AdminJobKind.auditBulkRetire,
      const JobParameters(maxScore: 0.2),
    );

    expect(outcome, isA<JobStarted>());
    expect((outcome as JobStarted).job.kind, AdminJobKind.auditBulkRetire);
    expect(jobs.started, [
      (AdminJobKind.auditBulkRetire, const JobParameters(maxScore: 0.2)),
    ]);
    expect(container.read(adminJobStarterProvider), isFalse);
  });

  test('a kind the server does not offer is unavailable', () async {
    jobs = FakeAdminJobsRepository(
      types: const [
        JobTypeInfo(
          kind: AdminJobKind.embedMissing,
          conflictGroup: 'embeddings',
          parameters: {},
        ),
      ],
    );
    await open();

    final outcome = await startKind(
      AdminJobKind.auditBulkApply,
      const JobParameters(minConfidence: 0.9),
    );

    expect(outcome, isA<JobTypeUnavailable>());
    expect(jobs.started, isEmpty);
  });

  test('a failed start is the failure', () async {
    jobs.startFailure = const AppFailure.upstream();
    await open();

    final outcome = await startKind(
      AdminJobKind.embedMissing,
      JobParameters.none,
    );

    expect(outcome, isA<JobStartFailed>());
    expect((outcome as JobStartFailed).failure, isA<UpstreamFailure>());
    expect(container.read(adminJobStarterProvider), isFalse);
  });

  test(
    'types that cannot be read are the failure, not "unavailable"',
    () async {
      jobs.typesFailure = const AppFailure.network();
      await open();

      final outcome = await startKind(
        AdminJobKind.embedMissing,
        JobParameters.none,
      );

      expect(outcome, isA<JobStartFailed>());
      expect((outcome as JobStartFailed).failure, isA<NetworkFailure>());
      expect(jobs.started, isEmpty);
    },
  );

  test('a conflict names the running job of the same group', () async {
    jobs
      ..jobs.add(testJob(id: 'running-1', kind: AdminJobKind.reembedAll))
      ..startFailure = const AppFailure.conflict();
    await open();

    final outcome = await startKind(
      AdminJobKind.embedMissing,
      JobParameters.none,
    );

    expect(outcome, isA<JobConflict>());
    expect((outcome as JobConflict).inTheWay?.id, 'running-1');
  });
}
