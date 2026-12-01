import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/network/sewlect_api_provider.dart';
import 'package:sewlect/features/profile/data/repositories/api_account_repository.dart';
import 'package:sewlect/features/profile/domain/repositories/account_repository.dart';

part 'account_repository_provider.g.dart';

@Riverpod(keepAlive: true)
AccountRepository accountRepository(Ref ref) =>
    ApiAccountRepository(ref.watch(sewlectApiProvider).account);
