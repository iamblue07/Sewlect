import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/admin/domain/models/admin_user.dart';

part 'admin_user_page.freezed.dart';

@freezed
abstract class AdminUserPage with _$AdminUserPage {
  const factory({
    required List<AdminUser> items,
    required int page,
    required int totalPages,
    required int totalElements,
  }) = _AdminUserPage;

  const new _();

  bool get hasMore => page + 1 < totalPages;
}
