import 'package:sewlect/features/admin/domain/models/admin_user.dart';
import 'package:sewlect/features/admin/domain/models/admin_user_page.dart';

abstract interface class AdminUsersRepository {
  /// Accounts whose email starts with [query], ordered by email. An empty
  /// [query] lists everyone.
  Future<AdminUserPage> search({
    required String query,
    required int page,
    required int size,
  });

  /// Makes the account Premium, or standard again.
  Future<AdminUser> setPremium(String userId, {required bool premium});
}
