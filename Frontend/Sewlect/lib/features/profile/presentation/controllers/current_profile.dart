import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/core/session/session_state.dart';
import 'package:sewlect/features/profile/data/repositories/profile_repository_provider.dart';
import 'package:sewlect/features/profile/domain/models/user_profile.dart';

part 'current_profile.g.dart';

@Riverpod(keepAlive: true, retry: noAutomaticRetry)
class CurrentProfile extends _$CurrentProfile {
  @override
  FutureOr<UserProfile?> build() =>
      switch (ref.watch(sessionControllerProvider)) {
        SessionSignedIn() => ref.watch(profileRepositoryProvider).getProfile(),
        SessionUnknown() || SessionSignedOut() => null,
      };

  void apply(UserProfile profile) {
    if (ref.read(sessionControllerProvider) is SessionSignedIn) {
      state = AsyncData(profile);
    }
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future.then<void>((_) {}, onError: (Object _) {});
  }
}
