import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_kind.dart';
import 'package:sewlect/features/admin/domain/enums/job_parameter.dart';

part 'job_type_info.freezed.dart';

/// A kind of job the server can start, and the parameters it accepts.
@freezed
abstract class JobTypeInfo with _$JobTypeInfo {
  const factory({
    required AdminJobKind kind,
    required String conflictGroup,
    required Set<JobParameter> parameters,
  }) = _JobTypeInfo;
}
