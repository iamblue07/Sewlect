import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/core/session/token_pair.dart';

part 'password_change.freezed.dart';

@freezed
sealed class PasswordChange with _$PasswordChange {
  const factory accepted(TokenPair tokens) = PasswordChangeAccepted;

  const factory wrongPassword() = PasswordChangeWrongPassword;
}
