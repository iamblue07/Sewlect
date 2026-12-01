import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/network/sewlect_api_provider.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/core/session/token_store_provider.dart';
import 'package:sewlect/features/auth/data/repositories/api_auth_repository.dart';
import 'package:sewlect/features/auth/domain/repositories/auth_repository.dart';

part 'auth_repository_provider.g.dart';

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) => ApiAuthRepository(
  client: ref.watch(sewlectApiProvider).authentication,
  tokenStore: ref.watch(tokenStoreProvider),
  session: ref.watch(sessionControllerProvider.notifier),
);
