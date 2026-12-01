import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/auth/domain/enums/email_issue.dart';
import 'package:sewlect/features/auth/domain/enums/password_issue.dart';

part 'auth_message.freezed.dart';

@freezed
sealed class AuthMessage with _$AuthMessage {
  const factory email(EmailIssue issue) = AuthEmailMessage;

  const factory password(PasswordIssue issue) = AuthPasswordMessage;

  const factory emailTaken() = AuthEmailTakenMessage;

  const factory wrongCredentials() = AuthWrongCredentialsMessage;

  const factory tooManyAttempts() = AuthTooManyAttemptsMessage;

  const factory checkDetails() = AuthCheckDetailsMessage;

  const factory server(String text) = AuthServerMessage;
}
