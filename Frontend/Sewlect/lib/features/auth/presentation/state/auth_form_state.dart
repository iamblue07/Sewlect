import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/auth/domain/models/email_address.dart';
import 'package:sewlect/features/auth/domain/models/password.dart';
import 'package:sewlect/features/auth/presentation/state/auth_message.dart';

part 'auth_form_state.freezed.dart';

@freezed
abstract class AuthFormState with _$AuthFormState {
  const factory({
    @Default('') String email,
    @Default('') String password,
    @Default(false) bool submitted,
    @Default(false) bool submitting,
    AppFailure? failure,
  }) = _AuthFormState;

  const new _();

  static const emailField = 'email';
  static const passwordField = 'password';

  AuthMessage? get emailMessage {
    if (submitted) {
      if (EmailAddress.validate(email) case final issue?) {
        return AuthMessage.email(issue);
      }
    }
    return switch (failure) {
      ConflictFailure() => const AuthMessage.emailTaken(),
      ValidationFailure(:final fieldErrors) => _server(fieldErrors[emailField]),
      _ => null,
    };
  }

  AuthMessage? get passwordMessage {
    if (submitted) {
      if (Password.validate(password) case final issue?) {
        return AuthMessage.password(issue);
      }
    }
    return switch (failure) {
      ValidationFailure(:final fieldErrors) => _server(
        fieldErrors[passwordField],
      ),
      _ => null,
    };
  }

  AuthMessage? get formMessage => switch (failure) {
    UnauthenticatedFailure() => const AuthMessage.wrongCredentials(),
    RateLimitedFailure() => const AuthMessage.tooManyAttempts(),
    ValidationFailure(:final fieldErrors) => _remaining(fieldErrors),
    _ => null,
  };

  bool get emailTaken => failure is ConflictFailure;

  @override
  String toString() =>
      'AuthFormState(email: $email, password: ***, submitted: $submitted, '
      'submitting: $submitting, failure: $failure)';

  static AuthMessage? _server(String? text) =>
      text == null ? null : AuthMessage.server(text);

  static AuthMessage? _remaining(Map<String, String> fieldErrors) {
    final remaining = [
      for (final MapEntry(:key, :value) in fieldErrors.entries)
        if (key != emailField && key != passwordField) value,
    ];
    if (remaining.isNotEmpty) {
      return AuthMessage.server(remaining.join('\n'));
    }
    return fieldErrors.isEmpty ? const AuthMessage.checkDetails() : null;
  }
}
