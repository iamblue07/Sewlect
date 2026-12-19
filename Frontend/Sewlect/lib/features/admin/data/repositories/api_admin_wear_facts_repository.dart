import 'package:sewlect/core/network/guard_api_call.dart';
import 'package:sewlect/features/admin/data/mappers/wear_profile_mapper.dart';
import 'package:sewlect/features/admin/domain/enums/wear_attribute.dart';
import 'package:sewlect/features/admin/domain/models/wear_profile.dart';
import 'package:sewlect/features/admin/domain/repositories/admin_wear_facts_repository.dart';
import 'package:sewlect_api/sewlect_api.dart';

final class ApiAdminWearFactsRepository implements AdminWearFactsRepository {
  new({required this._client});

  final AdminWearFactsClient _client;

  @override
  Future<WearProfile> get(String productId) async => (await guardApiCall(
    () => _client.get2(productId: productId),
  )).toDomain();

  @override
  Future<WearProfile> set(
    String productId,
    Map<WearAttribute, String> changes,
  ) async => (await guardApiCall(
    () => _client.update(productId: productId, body: changes.toRequest()),
  )).toDomain();
}
