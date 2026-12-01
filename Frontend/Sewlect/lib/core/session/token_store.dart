import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:sewlect/core/session/token_pair.dart';

final class TokenStore {
  new(this._storage);

  static const storageKey = 'sewlect.session.tokens';
  static const _accessTokenField = 'accessToken';
  static const _refreshTokenField = 'refreshToken';
  static const _accessExpiresAtField = 'accessExpiresAt';

  final FlutterSecureStorage _storage;
  TokenPair? _pair;
  bool _loaded = false;

  Future<TokenPair?> read() async {
    if (_loaded) {
      return _pair;
    }
    final stored = await _storage.read(key: storageKey);
    if (!_loaded) {
      _pair = _decode(stored);
      _loaded = true;
    }
    return _pair;
  }

  Future<void> write(TokenPair pair) async {
    _pair = pair;
    _loaded = true;
    await _storage.write(key: storageKey, value: _encode(pair));
  }

  Future<void> clear() async {
    _pair = null;
    _loaded = true;
    await _storage.delete(key: storageKey);
  }

  static String _encode(TokenPair pair) => jsonEncode({
    _accessTokenField: pair.accessToken,
    _refreshTokenField: pair.refreshToken,
    _accessExpiresAtField: pair.accessExpiresAt.toUtc().toIso8601String(),
  });

  static TokenPair? _decode(String? stored) {
    if (stored == null) {
      return null;
    }
    try {
      if (jsonDecode(stored) case {
        _accessTokenField: final String accessToken,
        _refreshTokenField: final String refreshToken,
        _accessExpiresAtField: final String accessExpiresAt,
      }) {
        final expiresAt = DateTime.tryParse(accessExpiresAt);
        return expiresAt == null
            ? null
            : TokenPair(
                accessToken: accessToken,
                refreshToken: refreshToken,
                accessExpiresAt: expiresAt.toUtc(),
              );
      }
      return null;
    } on FormatException {
      return null;
    }
  }
}
