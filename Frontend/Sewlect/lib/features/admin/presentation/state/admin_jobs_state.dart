import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/admin/domain/models/admin_job.dart';

part 'admin_jobs_state.freezed.dart';

@freezed
abstract class AdminJobsState with _$AdminJobsState {
  const factory({
    required List<AdminJob> jobs,
    required int page,
    required bool hasMore,
    @Default(false) bool loadingMore,
    AppFailure? loadMoreFailure,
  }) = _AdminJobsState;

  const new _();

  /// Jobs still doing work come first.
  List<AdminJob> get active => [
    for (final job in jobs)
      if (job.status.active) job,
  ];

  List<AdminJob> get history => [
    for (final job in jobs)
      if (!job.status.active) job,
  ];
}
