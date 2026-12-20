import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/async/debouncer.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/feedback/toast_tone.dart';
import 'package:sewlect/core/paging/paged.dart';
import 'package:sewlect/core/paging/paged_list_state.dart';
import 'package:sewlect/core/paging/paged_loading.dart';
import 'package:sewlect/core/paging/paging_tuning.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';
import 'package:sewlect/features/admin/data/repositories/admin_repository_providers.dart';
import 'package:sewlect/features/admin/domain/models/admin_user.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_failure_toast.dart';
import 'package:sewlect/features/admin/presentation/state/admin_tuning.dart';
import 'package:sewlect/features/admin/presentation/state/admin_users_state.dart';

part 'admin_users_controller.g.dart';

/// The Users section: accounts found by the start of their email, and the
/// role of each one.
@Riverpod(retry: noAutomaticRetry)
class AdminUsersController extends _$AdminUsersController
    with PagedLoading<AdminUser> {
  String _query = '';
  final Debouncer _debouncer = Debouncer(AdminTuning.searchDebounce);

  /// Tells the answer to the latest search from the ones it overtook.
  int _search = 0;

  @override
  Future<AdminUsersState> build() async {
    ref.onDispose(_debouncer.cancel);
    _search++;
    restartPaging();
    return _fresh(await _page(_query, 0));
  }

  /// The next pages are those of the search on screen.
  @override
  Future<Paged<AdminUser>> fetchPage(int pageIndex) =>
      _page(state.value?.query ?? _query, pageIndex);

  Future<Paged<AdminUser>> _page(String query, int pageIndex) => ref
      .read(adminUsersRepositoryProvider)
      .search(query: query, page: pageIndex, size: PagingTuning.pageSize);

  @override
  PagedListState<AdminUser>? get pagedList => state.value?.users;

  @override
  void writePagedList(PagedListState<AdminUser> list) {
    if (state.value case final current?) {
      state = AsyncData(current.copyWith(users: list));
    }
  }

  @override
  bool get pagingMounted => ref.mounted;

  @override
  Object pagedKey(AdminUser item) => item.id;

  @override
  void onLoadMoreFailed(AppFailure failure) =>
      ref.read(toastControllerProvider.notifier).showAdminFailure(failure);

  /// Searches once typing has paused. Lower-cased and trimmed, as the server
  /// reads it.
  void search(String text) {
    final query = text.trim().toLowerCase();
    _debouncer.cancel();
    if (query == _query) {
      return;
    }
    _debouncer.run(() => unawaited(_searchFor(query)));
  }

  /// Makes the account Premium, or standard again. On failure the row stays as
  /// it was and a toast says why.
  Future<void> setPremium(AdminUser user, {required bool premium}) async {
    final current = state.value;
    if (current == null || current.changing.contains(user.id)) {
      return;
    }
    state = AsyncData(
      current.copyWith(changing: {...current.changing, user.id}),
    );
    final toasts = ref.read(toastControllerProvider.notifier);
    AdminUser? changed;
    try {
      changed = await ref
          .read(adminUsersRepositoryProvider)
          .setPremium(user.id, premium: premium);
    } on AppFailure catch (failure) {
      if (failure is ConflictFailure) {
        toasts.show(
          (l10n) => l10n.adminUsersRoleConflict,
          tone: ToastTone.error,
          correlationId: failure.correlationId,
        );
      } else {
        toasts.showAdminFailure(failure);
      }
    }
    final latest = state.value;
    if (!ref.mounted || latest == null) {
      return;
    }
    state = AsyncData(
      latest.copyWith(
        changing: {...latest.changing}..remove(user.id),
        users: latest.users.copyWith(
          items: [
            for (final item in latest.users.items)
              if (item.id == user.id && changed != null) changed else item,
          ],
        ),
      ),
    );
  }

  Future<void> _searchFor(String query) async {
    _query = query;
    final search = ++_search;
    restartPaging();
    final current = state.value;
    state = current == null
        ? const AsyncLoading<AdminUsersState>()
        : AsyncData(current.copyWith(searching: true));
    try {
      final page = await _page(query, 0);
      if (ref.mounted && search == _search) {
        state = AsyncData(_fresh(page));
      }
    } on AppFailure catch (failure, stackTrace) {
      if (ref.mounted && search == _search) {
        state = AsyncError(failure, stackTrace);
      }
    }
  }

  AdminUsersState _fresh(Paged<AdminUser> page) =>
      AdminUsersState(query: _query, users: firstPage(page));
}
