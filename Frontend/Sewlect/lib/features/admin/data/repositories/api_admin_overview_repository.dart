import 'package:sewlect/core/network/guard_api_call.dart';
import 'package:sewlect/features/admin/data/mappers/admin_overview_mapper.dart';
import 'package:sewlect/features/admin/domain/models/admin_overview.dart';
import 'package:sewlect/features/admin/domain/repositories/admin_overview_repository.dart';
import 'package:sewlect_api/sewlect_api.dart';

final class ApiAdminOverviewRepository implements AdminOverviewRepository {
  new({required this._client});

  final AdminOverviewClient _client;

  @override
  Future<AdminOverview> overview() async =>
      (await guardApiCall(_client.overview)).toDomain();
}
