import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_kind.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_status.dart';
import 'package:sewlect/features/admin/domain/models/job_error.dart';
import 'package:sewlect/features/admin/domain/models/job_parameters.dart';

part 'admin_job.freezed.dart';

@freezed
abstract class AdminJob with _$AdminJob {
  const factory({
    required String id,
    required AdminJobKind kind,
    required String conflictGroup,
    required AdminJobStatus status,
    required JobParameters parameters,
    required int total,
    required int processed,
    required int failed,
    required int attempt,
    required bool cancelRequested,
    required List<JobError> recentErrors,
    required Map<String, int> summary,
    required DateTime createdAt,
    String? errorMessage,
    DateTime? startedAt,
    DateTime? lastProgressAt,
    DateTime? finishedAt,
    double? itemsPerMinute,
    DateTime? estimatedFinishAt,
  }) = _AdminJob;

  const new _();

  /// How far along it is, 0 to 1. A job that finished is complete.
  double get progress {
    if (status == AdminJobStatus.succeeded) {
      return 1;
    }
    if (total <= 0) {
      return 0;
    }
    return (processed / total).clamp(0, 1).toDouble();
  }

  /// What changed since the last look, so polling can tell when to back off.
  (AdminJobStatus, int, int, bool) get fingerprint =>
      (status, processed, failed, cancelRequested);
}
