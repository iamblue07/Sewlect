import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/admin/domain/enums/admin_user_role.dart';

part 'admin_user.freezed.dart';

@freezed
abstract class AdminUser with _$AdminUser {
  const factory({
    required String id,
    required String email,
    required AdminUserRole role,
    required DateTime createdAt,
    required int completedTryons,
    required bool freeTryonUsed,
    String? displayName,
  }) = _AdminUser;
}
