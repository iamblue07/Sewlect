import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/session/token_pair.dart';
import 'package:sewlect/core/session/token_store.dart';

void main() {
  final pair = TokenPair(
    accessToken: 'access',
    refreshToken: 'refresh',
    accessExpiresAt: DateTime.utc(2026, 11, 30, 12),
  );

  test('a written pair survives a new store instance', () async {
    FlutterSecureStorage.setMockInitialValues({});
    await TokenStore(const FlutterSecureStorage()).write(pair);

    final restored = await TokenStore(const FlutterSecureStorage()).read();

    expect(restored, pair);
    expect(restored!.accessExpiresAt.isUtc, isTrue);
  });

  test('clear removes the pair', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final store = TokenStore(const FlutterSecureStorage());
    await store.write(pair);

    await store.clear();

    expect(await store.read(), isNull);
    expect(await TokenStore(const FlutterSecureStorage()).read(), isNull);
  });

  test('a corrupt stored value reads as no session', () async {
    for (final stored in ['not json', '{"accessToken":"a"}', '[]']) {
      FlutterSecureStorage.setMockInitialValues({
        TokenStore.storageKey: stored,
      });

      expect(await TokenStore(const FlutterSecureStorage()).read(), isNull);
    }
  });

  test('a write during the first read wins', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final store = TokenStore(const FlutterSecureStorage());

    final reading = store.read();
    await store.write(pair);

    expect(await reading, pair);
  });

  test('the access expiry comes from expiresIn at receipt', () {
    final before = DateTime.now().toUtc();
    final received = TokenPair.received(
      accessToken: 'a',
      refreshToken: 'r',
      expiresIn: 900,
    );

    expect(received.accessExpiresAt.isUtc, isTrue);
    expect(
      received.accessExpiresAt.difference(before),
      greaterThanOrEqualTo(const Duration(seconds: 900)),
    );
    expect(
      received.isAccessValidAt(
        before.add(const Duration(seconds: 880)),
        margin: const Duration(seconds: 30),
      ),
      isFalse,
    );
  });
}
