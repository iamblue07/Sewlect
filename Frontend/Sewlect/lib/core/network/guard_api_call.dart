import 'package:dio/dio.dart';
import 'package:sewlect/core/network/dio_failure_mapper.dart';

Future<T> guardApiCall<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on DioException catch (exception, stackTrace) {
    Error.throwWithStackTrace(DioFailureMapper.map(exception), stackTrace);
  }
}
