import 'package:dio/dio.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/network/dio_failure_mapper.dart';

Future<T> guardApiCall<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on DioException catch (exception, stackTrace) {
    Error.throwWithStackTrace(DioFailureMapper.map(exception), stackTrace);
  } on Object catch (error, stackTrace) {
    if (_isParseError(error)) {
      Error.throwWithStackTrace(const AppFailure.unexpected(), stackTrace);
    }
    rethrow;
  }
}

bool _isParseError(Object error) =>
    error is TypeError ||
    error is FormatException ||
    error is BadKeyException ||
    error is CheckedFromJsonException;
