import 'dart:io';

import 'package:dio/dio.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/error/error_body_parser.dart';
import 'package:sewlect/core/network/api_headers.dart';

abstract final class DioFailureMapper {
  static const _outfitRuleViolation = 'OUTFIT_RULE_VIOLATION';

  static AppFailure map(DioException exception) {
    if (exception.error case final AppFailure failure) {
      return failure;
    }
    final response = exception.response;
    final body = ErrorBodyParser.parse(response?.data);
    final correlationId =
        body?.correlationId ??
        response?.headers.value(ApiHeaders.correlationId);
    final message = body?.message;

    return switch (exception.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError => AppFailure.network(
        correlationId: correlationId,
      ),
      DioExceptionType.unknown
          when exception.error is SocketException ||
              exception.error is HttpException =>
        AppFailure.network(correlationId: correlationId),
      DioExceptionType.badResponse => _fromStatus(
        response?.statusCode,
        correlationId: correlationId,
        message: message,
        fieldErrors: body?.fieldErrors ?? const {},
        code: body?.code,
      ),
      DioExceptionType.badCertificate ||
      DioExceptionType.transformTimeout ||
      DioExceptionType.cancel ||
      DioExceptionType.unknown => AppFailure.unexpected(
        correlationId: correlationId,
        message: message,
      ),
    };
  }

  static AppFailure _fromStatus(
    int? status, {
    required String? correlationId,
    required String? message,
    required Map<String, String> fieldErrors,
    required String? code,
  }) => switch (status) {
    HttpStatus.badRequest => AppFailure.validation(
      correlationId: correlationId,
      message: message,
      fieldErrors: fieldErrors,
    ),
    HttpStatus.unauthorized => AppFailure.unauthenticated(
      correlationId: correlationId,
      message: message,
    ),
    HttpStatus.forbidden => AppFailure.forbidden(
      correlationId: correlationId,
      message: message,
    ),
    HttpStatus.notFound => AppFailure.notFound(
      correlationId: correlationId,
      message: message,
    ),
    HttpStatus.conflict => AppFailure.conflict(
      correlationId: correlationId,
      message: message,
    ),
    HttpStatus.unprocessableEntity when code == _outfitRuleViolation =>
      AppFailure.outfitRuleViolation(
        correlationId: correlationId,
        message: message,
      ),
    HttpStatus.unprocessableEntity => AppFailure.contentBlocked(
      correlationId: correlationId,
      message: message,
    ),
    HttpStatus.tooManyRequests => AppFailure.rateLimited(
      correlationId: correlationId,
      message: message,
    ),
    HttpStatus.badGateway => AppFailure.upstream(
      correlationId: correlationId,
      message: message,
    ),
    HttpStatus.serviceUnavailable => AppFailure.unavailable(
      correlationId: correlationId,
      message: message,
    ),
    _ => AppFailure.unexpected(correlationId: correlationId, message: message),
  };
}
