import 'package:freezed_annotation/freezed_annotation.dart';

part 'job_error.freezed.dart';

@freezed
abstract class JobError with _$JobError {
  const factory({
    required String message,
    required DateTime occurredAt,
    String? subjectId,
  }) = _JobError;
}
