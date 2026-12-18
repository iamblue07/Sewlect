import 'dart:async';

import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/admin/domain/enums/admin_user_role.dart';
import 'package:sewlect/features/admin/domain/models/admin_user.dart';
import 'package:sewlect/features/admin/domain/models/admin_user_page.dart';
import 'package:sewlect/features/admin/domain/repositories/admin_users_repository.dart';

AdminUser testAdminUser(
  String email, {
  String? id,
  AdminUserRole role = AdminUserRole.standard,
  int completedTryons = 2,
  bool freeTryonUsed = false,
  String? displayName,
}) => AdminUser(
  id: id ?? 'id-$email',
  email: email,
  displayName: displayName,
  role: role,
  createdAt: DateTime.utc(2026, 12),
  completedTryons: completedTryons,
  freeTryonUsed: freeTryonUsed,
);

final class FakeAdminUsersRepository implements AdminUsersRepository {
  new([List<AdminUser>? users]) : users = users ?? [];

  final List<AdminUser> users;

  /// Every search asked for: the query and the page.
  final List<(String, int)> searches = [];
  final List<(String, bool)> changes = [];

  AppFailure? searchFailure;
  AppFailure? changeFailure;

  /// Holds a role change until it completes.
  Completer<void>? gate;

  @override
  Future<AdminUserPage> search({
    required String query,
    required int page,
    required int size,
  }) async {
    searches.add((query, page));
    if (searchFailure case final failure?) {
      throw failure;
    }
    final matching = [
      for (final user in users)
        if (user.email.startsWith(query)) user,
    ];
    final start = page * size;
    return AdminUserPage(
      items: matching.skip(start).take(size).toList(),
      page: page,
      totalPages: (matching.length / size).ceil(),
      totalElements: matching.length,
    );
  }

  @override
  Future<AdminUser> setPremium(String userId, {required bool premium}) async {
    changes.add((userId, premium));
    await gate?.future;
    if (changeFailure case final failure?) {
      throw failure;
    }
    final index = users.indexWhere((user) => user.id == userId);
    final changed = users[index].copyWith(
      role: premium ? AdminUserRole.premium : AdminUserRole.standard,
    );
    users[index] = changed;
    return changed;
  }
}
