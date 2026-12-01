import 'package:clock/clock.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/session/token_pair.dart';
import 'package:sewlect/core/session/token_store.dart';

typedef TokenRefresh = Future<TokenPair> Function(String refreshToken);

final class SessionRefreshCoordinator {
  new({
    required this._store,
    required this._refresh,
    required this._onSessionEnded,
  });

  static const accessExpirySafetyMargin = Duration(seconds: 30);

  final TokenStore _store;
  final TokenRefresh _refresh;
  final Future<void> Function() _onSessionEnded;
  Future<TokenPair>? _inFlight;

  Future<String> accessTokenForRequest() async {
    final pair = await _requirePair();
    if (pair.isAccessValidAt(clock.now(), margin: accessExpirySafetyMargin)) {
      return pair.accessToken;
    }
    return (await _refreshOnce(pair)).accessToken;
  }

  Future<void> recoverFromRejection(String rejectedAccessToken) async {
    final pair = await _requirePair();
    if (pair.accessToken == rejectedAccessToken) {
      await _refreshOnce(pair);
    }
  }

  Future<TokenPair> _requirePair() async =>
      await _store.read() ?? (throw const AppFailure.unauthenticated());

  Future<TokenPair> _refreshOnce(TokenPair stale) {
    if (_inFlight case final inFlight?) {
      return inFlight;
    }
    final run = _rotate(stale);
    _inFlight = run;
    return run.whenComplete(() {
      if (identical(_inFlight, run)) {
        _inFlight = null;
      }
    });
  }

  Future<TokenPair> _rotate(TokenPair stale) async {
    final current = await _requirePair();
    if (current.refreshToken != stale.refreshToken) {
      return current;
    }
    try {
      final fresh = await _refresh(current.refreshToken);
      await _store.write(fresh);
      return fresh;
    } on UnauthenticatedFailure {
      await _onSessionEnded();
      rethrow;
    }
  }
}
