import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_kind.dart';
import 'package:sewlect/features/admin/domain/enums/job_parameter.dart';
import 'package:sewlect/features/admin/domain/enums/job_unavailable_reason.dart';

part 'job_type_info.freezed.dart';

/// A kind of job the server knows, the parameters it accepts, and whether it
/// can run.
@freezed
abstract class JobTypeInfo with _$JobTypeInfo {
  const factory({
    required AdminJobKind kind,
    required String conflictGroup,
    required Set<JobParameter> parameters,
    @Default(true) bool available,
    JobUnavailableReason? unavailableReason,
  }) = _JobTypeInfo;
}
