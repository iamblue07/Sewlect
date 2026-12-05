import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/network/sewlect_api_provider.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/features/auth/data/repositories/api_account_security_repository.dart';
import 'package:sewlect/features/auth/domain/repositories/account_security_repository.dart';

part 'account_security_repository_provider.g.dart';

@Riverpod(keepAlive: true)
AccountSecurityRepository accountSecurityRepository(Ref ref) =>
    ApiAccountSecurityRepository(
      client: ref.watch(sewlectApiProvider).account,
      session: ref.watch(sessionControllerProvider.notifier),
    );
