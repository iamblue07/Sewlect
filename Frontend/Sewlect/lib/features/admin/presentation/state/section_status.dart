import 'package:sewlect/features/admin/domain/enums/admin_job_status.dart';
import 'package:sewlect/features/admin/domain/enums/admin_section.dart';
import 'package:sewlect/features/admin/domain/models/job_type_info.dart';
import 'package:sewlect/features/admin/presentation/state/admin_section_state.dart';

/// A section's state in one word, for its header and its chip.
sealed class SectionStatus {
  const new();

  static SectionStatus of(
    AdminSection section,
    AdminSectionState? jobs,
    List<JobTypeInfo> types,
  ) {
    if (jobs != null && jobs.active.isNotEmpty) {
      return SectionRunning(jobs.active.first.progress);
    }
    if (types.any(
      (type) => section.kinds.contains(type.kind) && !type.available,
    )) {
      return const SectionUnavailable();
    }
    final latest = jobs?.history.firstOrNull?.status;
    return latest == AdminJobStatus.failed ||
            latest == AdminJobStatus.interrupted
        ? const SectionNeedsAttention()
        : const SectionIdle();
  }
}

final class SectionRunning extends SectionStatus {
  const new(this.progress);

  final double progress;
}

final class SectionUnavailable extends SectionStatus {
  const new();
}

final class SectionNeedsAttention extends SectionStatus {
  const new();
}

final class SectionIdle extends SectionStatus {
  const new();
}
