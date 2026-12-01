import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/config/app_environment_provider.dart';
import 'package:sewlect/core/network/api_dio_factory.dart';

part 'unauthenticated_dio_provider.g.dart';

@Riverpod(keepAlive: true)
Dio unauthenticatedDio(Ref ref) {
  final dio = ApiDioFactory.create(ref.watch(appEnvironmentProvider).apiOrigin);
  ref.onDispose(dio.close);
  return dio;
}
