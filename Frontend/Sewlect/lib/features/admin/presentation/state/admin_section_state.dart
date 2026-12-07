import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/admin/domain/models/admin_job.dart';

part 'admin_section_state.freezed.dart';

/// One section's jobs: the latest few, and the ones being watched.
@freezed
abstract class AdminSectionState with _$AdminSectionState {
  const factory({
    @Default(<AdminJob>[]) List<AdminJob> history,

    /// Active jobs, plus any that stopped short while being watched.
    @Default(<AdminJob>[]) List<AdminJob> running,
    @Default(<String>{}) Set<String> acting,
  }) = _AdminSectionState;

  const new _();

  List<AdminJob> get active => [
    for (final job in running)
      if (job.status.active) job,
  ];
}
