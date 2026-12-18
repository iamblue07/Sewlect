import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/feedback/toast_tone.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';
import 'package:sewlect/features/admin/data/repositories/admin_repository_providers.dart';
import 'package:sewlect/features/admin/domain/models/admin_user.dart';
import 'package:sewlect/features/admin/domain/models/admin_user_page.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_failure_toast.dart';
import 'package:sewlect/features/admin/presentation/state/admin_users_state.dart';

part 'admin_users_controller.g.dart';

/// The Users section: accounts found by the start of their email, and the
/// role of each one.
@Riverpod(retry: noAutomaticRetry)
class AdminUsersController extends _$AdminUsersController {
  static const pageSize = 20;
  static const searchDebounce = Duration(milliseconds: 300);

  String _query = '';
  Timer? _debounce;

  /// Tells the answer to the latest search from the ones that were overtaken.
  int _generation = 0;

  @override
  Future<AdminUsersState> build() async {
    ref.onDispose(() => _debounce?.cancel());
    _generation++;
    final page = await ref
        .read(adminUsersRepositoryProvider)
        .search(query: _query, page: 0, size: pageSize);
    return _fresh(page);
  }

  /// Searches once typing has paused. Lower-cased and trimmed, as the server
  /// reads it.
  void search(String text) {
    final query = text.trim().toLowerCase();
    _debounce?.cancel();
    if (query == _query) {
      return;
    }
    _debounce = Timer(searchDebounce, () => unawaited(_search(query)));
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.loadingMore) {
      return;
    }
    final generation = _generation;
    state = AsyncData(current.copyWith(loadingMore: true));
    final toasts = ref.read(toastControllerProvider.notifier);
    try {
      final page = await ref
          .read(adminUsersRepositoryProvider)
          .search(
            query: current.query,
            page: current.page + 1,
            size: pageSize,
          );
      if (!ref.mounted || generation != _generation) {
        return;
      }
      final latest = state.value ?? current;
      state = AsyncData(
        latest.copyWith(
          users: [...latest.users, ...page.items],
          page: page.page,
          hasMore: page.hasMore,
          totalElements: page.totalElements,
          loadingMore: false,
        ),
      );
    } on AppFailure catch (failure) {
      if (!ref.mounted || generation != _generation) {
        return;
      }
      toasts.showAdminFailure(failure);
      state = AsyncData((state.value ?? current).copyWith(loadingMore: false));
    }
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
        users: [
          for (final item in latest.users)
            if (item.id == user.id && changed != null) changed else item,
        ],
      ),
    );
  }

  Future<void> _search(String query) async {
    _query = query;
    final generation = ++_generation;
    final current = state.value;
    state = current == null
        ? const AsyncLoading<AdminUsersState>()
        : AsyncData(current.copyWith(searching: true));
    try {
      final page = await ref
          .read(adminUsersRepositoryProvider)
          .search(query: query, page: 0, size: pageSize);
      if (ref.mounted && generation == _generation) {
        state = AsyncData(_fresh(page));
      }
    } on AppFailure catch (failure, stackTrace) {
      if (ref.mounted && generation == _generation) {
        state = AsyncError(failure, stackTrace);
      }
    }
  }

  AdminUsersState _fresh(AdminUserPage page) => AdminUsersState(
    query: _query,
    users: page.items,
    page: page.page,
    hasMore: page.hasMore,
    totalElements: page.totalElements,
  );
}
