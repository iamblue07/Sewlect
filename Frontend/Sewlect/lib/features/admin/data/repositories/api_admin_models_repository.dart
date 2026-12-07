import 'package:sewlect/core/network/guard_api_call.dart';
import 'package:sewlect/features/admin/data/mappers/admin_overview_mapper.dart';
import 'package:sewlect/features/admin/domain/enums/model_role.dart';
import 'package:sewlect/features/admin/domain/models/admin_models.dart';
import 'package:sewlect/features/admin/domain/repositories/admin_models_repository.dart';
import 'package:sewlect_api/sewlect_api.dart';

final class ApiAdminModelsRepository implements AdminModelsRepository {
  new({required this._client});

  final AdminModelsClient _client;

  @override
  Future<AdminModels> models() async =>
      (await guardApiCall(_client.get1)).toDomain();

  @override
  Future<AdminModels> select(ModelRole role, String model) async =>
      (await guardApiCall(
        () => _client.select(
          role: SelectRole.fromJson(role.wire),
          body: SelectModelRequest(model: model),
        ),
      )).toDomain();

  @override
  Future<AdminModels> activateShadow() async =>
      (await guardApiCall(_client.activate)).toDomain();

  @override
  Future<AdminModels> rollBack() async =>
      (await guardApiCall(_client.rollback)).toDomain();

  @override
  Future<AdminModels> discardShadow() async =>
      (await guardApiCall(_client.discard)).toDomain();
}
