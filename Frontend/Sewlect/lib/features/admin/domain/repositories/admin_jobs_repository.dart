import 'package:sewlect/features/admin/domain/enums/admin_job_kind.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_status.dart';
import 'package:sewlect/features/admin/domain/models/admin_job.dart';
import 'package:sewlect/features/admin/domain/models/admin_job_page.dart';
import 'package:sewlect/features/admin/domain/models/job_parameters.dart';
import 'package:sewlect/features/admin/domain/models/job_type_info.dart';

abstract interface class AdminJobsRepository {
  Future<List<JobTypeInfo>> types();

  /// Newest first. An empty [types] means every type.
  Future<AdminJobPage> list({
    AdminJobStatus? status,
    Set<AdminJobKind> types = const {},
    int page = 0,
    int size = 20,
  });

  Future<AdminJob> get(String id);

  Future<AdminJob> start(AdminJobKind kind, JobParameters parameters);

  Future<AdminJob> cancel(String id);

  Future<AdminJob> resume(String id);
}
