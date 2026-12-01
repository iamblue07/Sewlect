import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/core/session/session_state.dart';
import 'package:sewlect/features/profile/data/repositories/account_repository_provider.dart';
import 'package:sewlect/features/profile/domain/models/account.dart';

part 'current_account.g.dart';

@Riverpod(keepAlive: true, retry: noAutomaticRetry)
class CurrentAccount extends _$CurrentAccount {
  @override
  FutureOr<Account?> build() => switch (ref.watch(sessionControllerProvider)) {
    SessionSignedIn() => ref.watch(accountRepositoryProvider).getCurrent(),
    SessionUnknown() || SessionSignedOut() => null,
  };

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future.then<void>((_) {}, onError: (Object _) {});
  }
}
