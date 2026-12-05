import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/session/session_state.dart';
import 'package:sewlect/core/session/signed_out_reason.dart';
import 'package:sewlect/core/session/token_pair.dart';
import 'package:sewlect/core/session/token_store.dart';
import 'package:sewlect/core/session/token_store_provider.dart';

part 'session_controller.g.dart';

@Riverpod(keepAlive: true)
class SessionController extends _$SessionController {
  var _userSignOutInProgress = false;

  @override
  SessionState build() {
    unawaited(_restore(ref.watch(tokenStoreProvider)));
    return const SessionState.unknown();
  }

  Future<void> establish(TokenPair pair) async {
    await ref.read(tokenStoreProvider).write(pair);
    if (ref.mounted) {
      state = const SessionState.signedIn();
    }
  }

  Future<void> signOutByUser(Future<void> Function() revoke) async {
    _userSignOutInProgress = true;
    try {
      await revoke();
    } finally {
      _userSignOutInProgress = false;
      await end(reason: SignedOutReason.signedOutByUser);
    }
  }

  Future<void> end({required SignedOutReason reason}) async {
    if (state is SessionSignedOut) {
      return;
    }
    final effective =
        _userSignOutInProgress && reason == SignedOutReason.expired
        ? SignedOutReason.signedOutByUser
        : reason;
    await ref.read(tokenStoreProvider).clear();
    if (ref.mounted && state is! SessionSignedOut) {
      state = SessionState.signedOut(reason: effective);
    }
  }

  Future<void> _restore(TokenStore store) async {
    final pair = await store.read();
    if (ref.mounted && state is SessionUnknown) {
      state = pair == null
          ? const SessionState.signedOut(reason: SignedOutReason.noSession)
          : const SessionState.signedIn();
    }
  }
}
