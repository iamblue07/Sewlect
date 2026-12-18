import 'package:sewlect/features/admin/domain/enums/admin_user_role.dart';
import 'package:sewlect/features/admin/domain/models/admin_user.dart';
import 'package:sewlect/features/admin/domain/models/admin_user_page.dart';
import 'package:sewlect_api/sewlect_api.dart' as api;

extension AdminUserMapper on api.AdminUserResponse {
  AdminUser toDomain() => AdminUser(
    id: id,
    email: email,
    displayName: displayName,
    role: switch (role) {
      api.AdminUserResponseRoleKnown(
        value: api.AdminUserResponseRoleValue.admin,
      ) =>
        AdminUserRole.admin,
      api.AdminUserResponseRoleKnown(
        value: api.AdminUserResponseRoleValue.premium,
      ) =>
        AdminUserRole.premium,
      api.AdminUserResponseRoleKnown() ||
      api.AdminUserResponseRoleUnknown() => AdminUserRole.standard,
    },
    createdAt: createdAt.toUtc(),
    completedTryons: completedTryons,
    freeTryonUsed: freeTryonUsed,
  );
}

extension AdminUserPageMapper on api.AdminUserPageResponse {
  AdminUserPage toDomain() => AdminUserPage(
    items: [for (final user in items) user.toDomain()],
    page: page,
    totalPages: totalPages,
    totalElements: totalElements,
  );
}
