import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/core/session/session_state.dart';
import 'package:sewlect/core/session/signed_out_reason.dart';
import 'package:sewlect/core/session/token_pair.dart';
import 'package:sewlect/core/session/token_store.dart';
import 'package:sewlect/core/session/token_store_provider.dart';

void main() {
  final pair = TokenPair(
    accessToken: 'access',
    refreshToken: 'refresh',
    accessExpiresAt: DateTime.utc(2030),
  );

  ProviderContainer containerWith(TokenStore store) => ProviderContainer.test(
    overrides: [tokenStoreProvider.overrideWithValue(store)],
  );

  Future<SessionState> settled(ProviderContainer container) async {
    container.read(sessionControllerProvider);
    await Future<void>.delayed(Duration.zero);
    final state = container.read(sessionControllerProvider);
    return state;
  }

  test('starts unknown, then signed out with an empty store', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final container = containerWith(TokenStore(const FlutterSecureStorage()));

    expect(container.read(sessionControllerProvider), isA<SessionUnknown>());
    expect(
      await settled(container),
      const SessionState.signedOut(reason: SignedOutReason.noSession),
    );
  });

  test('restores a stored pair as signed in', () async {
    FlutterSecureStorage.setMockInitialValues({});
    await TokenStore(const FlutterSecureStorage()).write(pair);
    final container = containerWith(TokenStore(const FlutterSecureStorage()));

    expect(await settled(container), isA<SessionSignedIn>());
  });

  test('establish stores the pair; end clears it with its reason', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final store = TokenStore(const FlutterSecureStorage());
    final container = containerWith(store);
    final controller = container.read(sessionControllerProvider.notifier);

    await controller.establish(pair);

    expect(container.read(sessionControllerProvider), isA<SessionSignedIn>());
    expect(await store.read(), pair);

    await controller.end(reason: SignedOutReason.signedOutByUser);

    expect(
      container.read(sessionControllerProvider),
      const SessionState.signedOut(reason: SignedOutReason.signedOutByUser),
    );
    expect(await store.read(), isNull);
  });

  test('an expiry during a user sign-out ends as signedOutByUser', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final container = containerWith(TokenStore(const FlutterSecureStorage()));
    final controller = container.read(sessionControllerProvider.notifier);
    await controller.establish(pair);
    final seen = <SessionState>[];
    container.listen(sessionControllerProvider, (_, next) => seen.add(next));

    await controller.signOutByUser(
      () => controller.end(reason: SignedOutReason.expired),
    );

    expect(
      seen,
      isNot(
        contains(
          isA<SessionSignedOut>().having(
            (s) => s.reason,
            'reason',
            SignedOutReason.expired,
          ),
        ),
      ),
    );
    expect(
      container.read(sessionControllerProvider),
      const SessionState.signedOut(reason: SignedOutReason.signedOutByUser),
    );
  });

  test('end does nothing once the session is signed out', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final container = containerWith(TokenStore(const FlutterSecureStorage()));
    final controller = container.read(sessionControllerProvider.notifier);
    await controller.establish(pair);
    await controller.end(reason: SignedOutReason.accountDeleted);
    final seen = <SessionState>[];
    container.listen(sessionControllerProvider, (_, next) => seen.add(next));

    await controller.end(reason: SignedOutReason.expired);

    expect(seen, isEmpty);
    expect(
      container.read(sessionControllerProvider),
      const SessionState.signedOut(reason: SignedOutReason.accountDeleted),
    );
  });

  test('of two concurrent ends the first one wins', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final container = containerWith(TokenStore(const FlutterSecureStorage()));
    final controller = container.read(sessionControllerProvider.notifier);
    await controller.establish(pair);

    await Future.wait([
      controller.end(reason: SignedOutReason.accountDeleted),
      controller.end(reason: SignedOutReason.expired),
    ]);

    expect(
      container.read(sessionControllerProvider),
      const SessionState.signedOut(reason: SignedOutReason.accountDeleted),
    );
  });

  test('an establish before the restore finishes is not overwritten', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final container = containerWith(TokenStore(const FlutterSecureStorage()));

    final controller = container.read(sessionControllerProvider.notifier);
    await controller.establish(pair);
    await Future<void>.delayed(Duration.zero);

    expect(container.read(sessionControllerProvider), isA<SessionSignedIn>());
  });
}
