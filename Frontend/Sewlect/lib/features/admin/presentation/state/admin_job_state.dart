import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/admin/domain/models/admin_job.dart';

part 'admin_job_state.freezed.dart';

@freezed
abstract class AdminJobState with _$AdminJobState {
  const factory({required AdminJob job, @Default(false) bool acting}) =
      _AdminJobState;
}
