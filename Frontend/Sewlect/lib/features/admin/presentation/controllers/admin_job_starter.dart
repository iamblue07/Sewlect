import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';
import 'package:sewlect/features/admin/data/repositories/admin_repository_providers.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_kind.dart';
import 'package:sewlect/features/admin/domain/enums/admin_section.dart';
import 'package:sewlect/features/admin/domain/models/admin_job.dart';
import 'package:sewlect/features/admin/domain/models/job_parameters.dart';
import 'package:sewlect/features/admin/domain/models/job_type_info.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_jobs_controller.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_overview_controller.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_section_controller.dart';
import 'package:sewlect/features/admin/presentation/state/start_outcome.dart';

part 'admin_job_starter.g.dart';

/// The kinds of job the server can start.
@riverpod
Future<List<JobTypeInfo>> adminJobTypes(Ref ref) =>
    ref.watch(adminJobsRepositoryProvider).types();

/// Starts jobs. The state is true while a start is in flight.
@Riverpod(retry: noAutomaticRetry)
class AdminJobStarter extends _$AdminJobStarter {
  @override
  bool build() => false;

  /// Starts a job of [kind], if the server offers that kind. The kinds are
  /// read fresh: the cached list retries a failure in the background and may
  /// not be listened to.
  Future<StartOutcome> startKind(
    AdminJobKind kind,
    JobParameters parameters,
  ) async {
    if (state) {
      return const JobConflict();
    }
    state = true;
    final repository = ref.read(adminJobsRepositoryProvider);
    try {
      final types = await repository.types();
      final type = types.where((type) => type.kind == kind).firstOrNull;
      if (type == null) {
        return const JobTypeUnavailable();
      }
      try {
        final job = await repository.start(kind, parameters);
        ref.invalidate(adminOverviewControllerProvider);
        if (AdminSection.of(kind) case final section?) {
          ref
            ..invalidate(adminSectionControllerProvider(section))
            ..invalidate(adminJobsControllerProvider(section));
        }
        return JobStarted(job);
      } on ConflictFailure {
        return JobConflict(inTheWay: await _inTheWay(type));
      }
    } on AppFailure catch (failure) {
      return JobStartFailed(failure);
    } finally {
      if (ref.mounted) {
        state = false;
      }
    }
  }

  Future<AdminJob?> _inTheWay(JobTypeInfo type) async {
    try {
      final page = await ref.read(adminJobsRepositoryProvider).list();
      for (final job in page.items) {
        if (job.status.active && job.conflictGroup == type.conflictGroup) {
          return job;
        }
      }
    } on AppFailure {
      return null;
    }
    return null;
  }
}
