import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_failure.freezed.dart';

@freezed
sealed class AppFailure with _$AppFailure implements Exception {
  const factory validation({
    String? correlationId,
    String? message,
    @Default(<String, String>{}) Map<String, String> fieldErrors,
  }) = ValidationFailure;

  const factory unauthenticated({String? correlationId, String? message}) =
      UnauthenticatedFailure;

  const factory forbidden({String? correlationId, String? message}) =
      ForbiddenFailure;

  const factory notFound({String? correlationId, String? message}) =
      NotFoundFailure;

  const factory conflict({String? correlationId, String? message}) =
      ConflictFailure;

  const factory contentBlocked({String? correlationId, String? message}) =
      ContentBlockedFailure;

  /// A swap or an added piece doesn't go with the rest of the outfit (422
  /// `OUTFIT_RULE_VIOLATION`). Only a stale list of pieces can cause it.
  const factory outfitRuleViolation({String? correlationId, String? message}) =
      OutfitRuleViolationFailure;

  const factory rateLimited({String? correlationId, String? message}) =
      RateLimitedFailure;

  const factory upstream({String? correlationId, String? message}) =
      UpstreamFailure;

  const factory unavailable({String? correlationId, String? message}) =
      UnavailableFailure;

  const factory network({String? correlationId, String? message}) =
      NetworkFailure;

  const factory timedOut({String? correlationId, String? message}) =
      TimedOutFailure;

  const factory unexpected({String? correlationId, String? message}) =
      UnexpectedFailure;
}
