import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/core/paging/paged_list_state.dart';
import 'package:sewlect/features/admin/domain/models/admin_user.dart';

part 'admin_users_state.freezed.dart';

@freezed
abstract class AdminUsersState with _$AdminUsersState {
  const factory({
    required String query,
    required PagedListState<AdminUser> users,

    /// A new search is out and these are still the earlier answers.
    @Default(false) bool searching,

    /// The ids of the accounts whose role is being changed.
    @Default(<String>{}) Set<String> changing,
  }) = _AdminUsersState;
}
