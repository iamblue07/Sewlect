import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/features/auth/data/repositories/auth_repository_provider.dart';
import 'package:sewlect/features/auth/domain/models/email_address.dart';
import 'package:sewlect/features/auth/domain/models/password.dart';
import 'package:sewlect/features/auth/presentation/state/auth_form_state.dart';
import 'package:sewlect/features/auth/presentation/state/auth_mode.dart';

part 'auth_controller.g.dart';

@riverpod
class AuthController extends _$AuthController {
  @override
  AuthFormState build() => const AuthFormState();

  void changeEmail(String email) {
    if (email != state.email) {
      state = state.copyWith(email: email, failure: null);
    }
  }

  void changePassword(String password) {
    if (password != state.password) {
      state = state.copyWith(password: password, failure: null);
    }
  }

  void switchMode() {
    state = state.copyWith(submitted: false, failure: null);
  }

  Future<void> submit(AuthMode mode) async {
    if (state.submitting) {
      return;
    }
    state = state.copyWith(submitted: true, failure: null);
    if (EmailAddress.validate(state.email) != null ||
        Password.validate(state.password) != null) {
      return;
    }
    final email = EmailAddress(state.email);
    final password = Password(state.password);
    state = state.copyWith(submitting: true);
    try {
      final repository = ref.read(authRepositoryProvider);
      final pair = switch (mode) {
        AuthMode.signIn => await repository.signIn(email, password),
        AuthMode.createAccount => await repository.register(email, password),
      };
      if (!ref.mounted) {
        return;
      }
      await ref.read(sessionControllerProvider.notifier).establish(pair);
    } on AppFailure catch (failure) {
      if (!ref.mounted) {
        return;
      }
      final inline = _isShownInline(failure, mode);
      state = state.copyWith(
        submitting: false,
        failure: inline ? failure : null,
      );
      if (!inline) {
        ref.read(toastControllerProvider.notifier).showFailure(failure);
      }
    }
  }

  /// Ends the session here and on the server.
  Future<void> signOut() => ref.read(authRepositoryProvider).signOut();

  static bool _isShownInline(AppFailure failure, AuthMode mode) =>
      switch (failure) {
        ValidationFailure() || RateLimitedFailure() => true,
        UnauthenticatedFailure() => mode == AuthMode.signIn,
        ConflictFailure() => mode == AuthMode.createAccount,
        _ => false,
      };
}
