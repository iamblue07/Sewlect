import 'package:sewlect/core/network/guard_api_call.dart';
import 'package:sewlect/features/admin/data/mappers/admin_user_mapper.dart';
import 'package:sewlect/features/admin/domain/models/admin_user.dart';
import 'package:sewlect/features/admin/domain/models/admin_user_page.dart';
import 'package:sewlect/features/admin/domain/repositories/admin_users_repository.dart';
import 'package:sewlect_api/sewlect_api.dart';

final class ApiAdminUsersRepository implements AdminUsersRepository {
  new({required this._client});

  final AdminUsersClient _client;

  @override
  Future<AdminUserPage> search({
    required String query,
    required int page,
    required int size,
  }) async => (await guardApiCall(
    () => _client.search(query2: query, page: page, size: size),
  )).toDomain();

  @override
  Future<AdminUser> setPremium(String userId, {required bool premium}) async =>
      (await guardApiCall(
        () => _client.changeRole(
          userId: userId,
          body: ChangeUserRoleRequest(
            role: premium
                ? ChangeUserRoleRequestRole.premium
                : ChangeUserRoleRequestRole.user,
          ),
        ),
      )).toDomain();
}
