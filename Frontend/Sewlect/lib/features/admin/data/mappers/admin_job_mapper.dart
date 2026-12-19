import 'package:sewlect/features/admin/domain/enums/admin_job_kind.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_status.dart';
import 'package:sewlect/features/admin/domain/enums/job_parameter.dart';
import 'package:sewlect/features/admin/domain/enums/job_unavailable_reason.dart';
import 'package:sewlect/features/admin/domain/enums/wear_profile_mode.dart';
import 'package:sewlect/features/admin/domain/models/admin_job.dart';
import 'package:sewlect/features/admin/domain/models/admin_job_page.dart';
import 'package:sewlect/features/admin/domain/models/job_error.dart';
import 'package:sewlect/features/admin/domain/models/job_parameters.dart';
import 'package:sewlect/features/admin/domain/models/job_type_info.dart';
import 'package:sewlect_api/sewlect_api.dart' as api;

extension AdminJobResponseMapper on api.AdminJobResponse {
  AdminJob toDomain() => AdminJob(
    id: id,
    kind: AdminJobKind.fromWire(type),
    conflictGroup: conflictGroup,
    status: AdminJobStatus.fromWire(status.toJson()),
    parameters: parameters.toDomain(),
    total: total,
    processed: processed,
    failed: failed,
    attempt: attempt,
    cancelRequested: cancelRequested,
    recentErrors: [
      for (final error in recentErrors)
        JobError(
          message: error.message,
          occurredAt: error.occurredAt.toUtc(),
          subjectId: error.subjectId,
        ),
    ],
    summary: summary,
    createdAt: createdAt.toUtc(),
    errorMessage: errorMessage,
    startedAt: startedAt?.toUtc(),
    lastProgressAt: lastProgressAt?.toUtc(),
    finishedAt: finishedAt?.toUtc(),
    itemsPerMinute: itemsPerMinute?.toDouble(),
    estimatedFinishAt: estimatedFinishAt?.toUtc(),
  );
}

extension JobParametersMapper on api.JobParameters {
  JobParameters toDomain() => JobParameters(
    limit: limit,
    model: model,
    thresholds: thresholds?.map(
      (key, value) => MapEntry(key, value.toDouble()),
    ),
    minConfidence: minConfidence?.toDouble(),
    reaudit: reaudit,
    maxScore: maxScore?.toDouble(),
    dryRun: dryRun,
    mode: WearProfileMode.fromWire(mode),
  );
}

extension AdminJobPageMapper on api.AdminJobPageResponse {
  AdminJobPage toDomain() => AdminJobPage(
    items: [for (final job in items) job.toDomain()],
    page: page,
    totalPages: totalPages,
    totalElements: totalElements,
  );
}

extension JobTypeResponseMapper on api.JobTypeResponse {
  JobTypeInfo toDomain() => JobTypeInfo(
    kind: AdminJobKind.fromWire(type),
    conflictGroup: conflictGroup,
    parameters: {for (final wire in parameters) ?JobParameter.fromWire(wire)},
    available: available,
    unavailableReason: switch (unavailableReason) {
      null => null,
      final reason => JobUnavailableReason.fromWire(reason.toJson()),
    },
  );
}

extension StartJobMapper on JobParameters {
  api.StartJobRequest toRequest(AdminJobKind kind) => api.StartJobRequest(
    type: kind.wire,
    limit: limit,
    model: model,
    thresholds: thresholds,
    minConfidence: minConfidence,
    reaudit: reaudit,
    maxScore: maxScore,
    dryRun: dryRun,
    mode: switch (mode) {
      final mode? => api.StartJobRequestMode.fromJson(mode.wire),
      null => null,
    },
  );
}
