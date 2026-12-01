import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/config/app_environment_provider.dart';
import 'package:sewlect/core/network/api_dio_factory.dart';
import 'package:sewlect/core/session/auth_interceptor.dart';
import 'package:sewlect/core/session/session_refresh_coordinator_provider.dart';

part 'api_dio_provider.g.dart';

@Riverpod(keepAlive: true)
Dio apiDio(Ref ref) {
  final dio = ApiDioFactory.create(ref.watch(appEnvironmentProvider).apiOrigin);
  dio.interceptors.add(
    AuthInterceptor(
      coordinator: ref.watch(sessionRefreshCoordinatorProvider),
      retryClient: dio,
    ),
  );
  ref.onDispose(dio.close);
  return dio;
}
