import 'package:freezed_annotation/freezed_annotation.dart';

part 'job_parameters.freezed.dart';

/// What a job was started with. The same shape starts one.
@freezed
abstract class JobParameters with _$JobParameters {
  const factory({
    int? limit,
    String? model,
    Map<String, double>? thresholds,
    double? minConfidence,
    bool? reaudit,
    double? maxScore,
    bool? dryRun,
    bool? reprofile,
  }) = _JobParameters;

  const new _();

  static const none = JobParameters();
}
