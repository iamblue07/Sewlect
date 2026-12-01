import 'package:sewlect/features/auth/domain/enums/email_issue.dart';
import 'package:sewlect/features/auth/domain/enums/password_issue.dart';
import 'package:sewlect/features/auth/presentation/state/auth_message.dart';
import 'package:sewlect/l10n/app_localizations.dart';

extension AuthMessageText on AuthMessage {
  String text(AppLocalizations l10n) => switch (this) {
    AuthEmailMessage(issue: EmailIssue.empty) => l10n.authEmailEmpty,
    AuthEmailMessage(issue: EmailIssue.invalidFormat) => l10n.authEmailInvalid,
    AuthPasswordMessage(issue: PasswordIssue.tooShort) =>
      l10n.authPasswordTooShort,
    AuthPasswordMessage(issue: PasswordIssue.tooLong) =>
      l10n.authPasswordTooLong,
    AuthEmailTakenMessage() => l10n.authEmailTaken,
    AuthWrongCredentialsMessage() => l10n.authWrongCredentials,
    AuthTooManyAttemptsMessage() => l10n.authTooManyAttempts,
    AuthCheckDetailsMessage() => l10n.failureValidation,
    AuthServerMessage(:final text) => text,
  };
}
