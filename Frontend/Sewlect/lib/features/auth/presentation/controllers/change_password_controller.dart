import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/features/auth/data/repositories/account_security_repository_provider.dart';
import 'package:sewlect/features/auth/domain/models/password.dart';
import 'package:sewlect/features/auth/domain/models/password_change.dart';
import 'package:sewlect/features/auth/presentation/state/change_password_state.dart';

part 'change_password_controller.g.dart';

@riverpod
class ChangePasswordController extends _$ChangePasswordController {
  @override
  ChangePasswordState build() => const ChangePasswordState();

  void edited() {
    if (!state.saving && state != const ChangePasswordState()) {
      state = const ChangePasswordState();
    }
  }

  Future<bool> submit({
    required String current,
    required String next,
    required String confirmation,
  }) async {
    if (state.saving) {
      return false;
    }
    final newIssue = Password.validate(next);
    final checked = ChangePasswordState(
      currentMissing: current.isEmpty,
      newIssue: newIssue,
      unchanged: newIssue == null && next == current,
      mismatch: next != confirmation,
    );
    if (checked.currentMissing ||
        newIssue != null ||
        checked.unchanged ||
        checked.mismatch) {
      state = checked;
      return false;
    }
    state = const ChangePasswordState(saving: true);
    final repository = ref.read(accountSecurityRepositoryProvider);
    final session = ref.read(sessionControllerProvider.notifier);
    final toasts = ref.read(toastControllerProvider.notifier);
    final link = ref.keepAlive();
    try {
      switch (await repository.changePassword(current, Password(next))) {
        case PasswordChangeAccepted(:final tokens):
          await session.establish(tokens);
          toasts.show((l10n) => l10n.settingsPasswordChanged);
          return true;
        case PasswordChangeWrongPassword():
          if (ref.mounted) {
            state = const ChangePasswordState(currentWrong: true);
          }
          return false;
      }
    } on AppFailure catch (failure) {
      if (ref.mounted) {
        state = ChangePasswordState(failure: failure);
      }
      return false;
    } finally {
      link.close();
    }
  }
}
