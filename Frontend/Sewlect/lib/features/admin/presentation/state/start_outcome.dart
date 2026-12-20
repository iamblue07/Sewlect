import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/admin/domain/models/admin_job.dart';

/// What happened when a job was started.
sealed class StartOutcome {
  const new();
}

final class JobStarted extends StartOutcome {
  const new(this.job);

  final AdminJob job;
}

/// Another job of the same group is running. [inTheWay] is it, when known.
final class JobConflict extends StartOutcome {
  const new({this.inTheWay});

  final AdminJob? inTheWay;
}

/// The server does not offer this kind of job.
final class JobTypeUnavailable extends StartOutcome {
  const new();
}

final class JobStartFailed extends StartOutcome {
  const new(this.failure);

  final AppFailure failure;
}
