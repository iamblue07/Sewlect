import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/core/session/token_pair.dart';
import 'package:sewlect/core/session/token_store.dart';
import 'package:sewlect/core/session/token_store_provider.dart';
import 'package:sewlect/features/profile/profile.dart';

import '../../../../helpers/fake_profile_repository.dart';

void main() {
  const profile = UserProfile(styleTags: [], averageBudgetPerOutfit: 200);

  late FakeProfileRepository repository;
  late ProviderContainer container;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    repository = FakeProfileRepository(profile: profile);
    container = ProviderContainer.test(
      overrides: [
        tokenStoreProvider.overrideWithValue(
          TokenStore(const FlutterSecureStorage()),
        ),
        profileRepositoryProvider.overrideWithValue(repository),
      ],
    )..listen(currentProfileProvider, (_, _) {});
  });

  Future<void> signIn() => container
      .read(sessionControllerProvider.notifier)
      .establish(
        TokenPair(
          accessToken: 'access',
          refreshToken: 'refresh',
          accessExpiresAt: DateTime.utc(2030),
        ),
      );

  test('is null while signed out', () async {
    await Future<void>.delayed(Duration.zero);

    expect(container.read(currentProfileProvider).value, isNull);
    expect(repository.calls, isEmpty);
  });

  test('loads once signed in', () async {
    await signIn();

    expect(await container.read(currentProfileProvider.future), profile);
  });

  test('refresh reads the profile again', () async {
    await signIn();
    await container.read(currentProfileProvider.future);
    repository.profile = profile.copyWith(averageBudgetPerOutfit: 90);

    await container.read(currentProfileProvider.notifier).refresh();

    expect(
      container.read(currentProfileProvider).value?.averageBudgetPerOutfit,
      90,
    );
  });
}
