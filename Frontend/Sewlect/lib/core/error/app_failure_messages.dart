import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/l10n/app_localizations.dart';

extension AppFailureMessages on AppFailure {
  String userMessage(AppLocalizations l10n) => switch (this) {
    ValidationFailure() => l10n.failureValidation,
    UnauthenticatedFailure() => l10n.failureUnauthenticated,
    ForbiddenFailure() => l10n.failureForbidden,
    NotFoundFailure() => l10n.failureNotFound,
    ConflictFailure() => l10n.failureConflict,
    ContentBlockedFailure() => l10n.failureContentBlocked,
    OutfitRuleViolationFailure() => l10n.failureOutfitRuleViolation,
    RateLimitedFailure() => l10n.failureRateLimited,
    UpstreamFailure() => l10n.failureUpstream,
    UnavailableFailure() => l10n.failureUnavailable,
    NetworkFailure() => l10n.failureNetwork,
    TimedOutFailure() => l10n.failureTimedOut,
    UnexpectedFailure() => l10n.failureUnexpected,
  };
}
