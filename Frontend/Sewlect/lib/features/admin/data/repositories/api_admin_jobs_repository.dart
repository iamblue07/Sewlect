import 'package:sewlect/core/network/guard_api_call.dart';
import 'package:sewlect/core/paging/paged.dart';
import 'package:sewlect/core/paging/paging_tuning.dart';
import 'package:sewlect/features/admin/data/mappers/admin_job_mapper.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_kind.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_status.dart';
import 'package:sewlect/features/admin/domain/models/admin_job.dart';
import 'package:sewlect/features/admin/domain/models/job_parameters.dart';
import 'package:sewlect/features/admin/domain/models/job_type_info.dart';
import 'package:sewlect/features/admin/domain/repositories/admin_jobs_repository.dart';
import 'package:sewlect_api/sewlect_api.dart' hide JobParameters;

final class ApiAdminJobsRepository implements AdminJobsRepository {
  new({required this._client});

  final AdminJobsClient _client;

  @override
  Future<List<JobTypeInfo>> types() async {
    final types = await guardApiCall(_client.listTypes);
    return [
      for (final type in types)
        if (type.toDomain() case final info
            when info.kind != AdminJobKind.unknown)
          info,
    ];
  }

  @override
  Future<Paged<AdminJob>> list({
    AdminJobStatus? status,
    Set<AdminJobKind> types = const {},
    int page = 0,
    int? size,
  }) async => (await guardApiCall(
    () => _client.list1(
      status: status == null ? null : List1Status.fromJson(status.wire),
      type: types.isEmpty ? null : [for (final kind in types) kind.wire],
      page: page,
      size: size ?? PagingTuning.pageSize,
    ),
  )).toDomain();

  @override
  Future<AdminJob> get(String id) async =>
      (await guardApiCall(() => _client.get3(id: id))).toDomain();

  @override
  Future<AdminJob> start(AdminJobKind kind, JobParameters parameters) async =>
      (await guardApiCall(
        () => _client.start1(body: parameters.toRequest(kind)),
      )).toDomain();

  @override
  Future<AdminJob> cancel(String id) async =>
      (await guardApiCall(() => _client.cancel(id: id))).toDomain();

  @override
  Future<AdminJob> resume(String id) async =>
      (await guardApiCall(() => _client.resume(id: id))).toDomain();
}
