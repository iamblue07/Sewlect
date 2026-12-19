import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/error/app_failure_messages.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/feedback/toast_tone.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/core/session/token_pair.dart';
import 'package:sewlect/core/session/token_store.dart';
import 'package:sewlect/core/session/token_store_provider.dart';
import 'package:sewlect/features/profile/profile.dart';

import '../../../../helpers/fake_profile_repository.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  late FakeProfileRepository repository;
  late ProviderContainer container;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    repository = FakeProfileRepository();
    container =
        ProviderContainer.test(
            overrides: [
              tokenStoreProvider.overrideWithValue(
                TokenStore(const FlutterSecureStorage()),
              ),
              profileRepositoryProvider.overrideWithValue(repository),
            ],
          )
          ..listen(currentProfileProvider, (_, _) {})
          ..listen(seasonPreferenceProvider, (_, _) {})
          ..listen(feedRestartsProvider, (_, _) {});
  });

  Future<void> signIn() async {
    await container
        .read(sessionControllerProvider.notifier)
        .establish(
          TokenPair(
            accessToken: 'access',
            refreshToken: 'refresh',
            accessExpiresAt: DateTime.utc(2030),
          ),
        );
    await container.read(currentProfileProvider.future);
  }

  SeasonPreference preference() =>
      container.read(seasonPreferenceProvider.notifier);

  bool? value() => container.read(seasonPreferenceProvider);

  List<String> toasts() => [
    for (final toast in container.read(toastControllerProvider))
      toast.message(testL10n),
  ];

  test('follows the profile, which defaults to on', () async {
    await signIn();

    expect(value(), isTrue);
  });

  test('is unknown while signed out, and cannot be changed', () async {
    await Future<void>.delayed(Duration.zero);

    expect(value(), isNull);
    await preference().set(on: false);
    expect(repository.calls, isEmpty);
  });

  test('turning it off saves only that, and starts the feed again', () async {
    await signIn();

    await preference().set(on: false);

    expect(repository.calls.last, ('season', false));
    expect(value(), isFalse);
    expect(
      container.read(currentProfileProvider).value?.matchCurrentSeason,
      isFalse,
    );
    expect(container.read(feedRestartsProvider), 1);
    expect(toasts(), [testL10n.seasonToastOff]);
  });

  test('turning it on says so', () async {
    repository.profile = repository.profile.copyWith(matchCurrentSeason: false);
    await signIn();

    await preference().set(on: true);

    expect(value(), isTrue);
    expect(container.read(feedRestartsProvider), 1);
    expect(toasts(), [testL10n.seasonToastOn]);
  });

  test('a saved setting that kept the feed says that, and does not '
      'start it again', () async {
    repository.seasonClearsFeed = false;
    await signIn();

    await preference().set(on: false);

    expect(value(), isFalse);
    expect(container.read(feedRestartsProvider), 0);
    expect(toasts(), [testL10n.seasonToastSaved]);
  });

  test('the value changes at once, before the server answers', () async {
    await signIn();

    final saving = preference().set(on: false);

    expect(value(), isFalse);
    await saving;
  });

  test('a refusal puts the value back and shows the failure', () async {
    repository.failWith = (call) =>
        call is (String, bool) ? const AppFailure.network() : null;
    await signIn();

    await preference().set(on: false);

    expect(value(), isTrue);
    expect(
      container.read(currentProfileProvider).value?.matchCurrentSeason,
      isTrue,
    );
    expect(container.read(feedRestartsProvider), 0);
    final toast = container.read(toastControllerProvider).single;
    expect(toast.tone, ToastTone.error);
    expect(
      toast.message(testL10n),
      const AppFailure.network().userMessage(testL10n),
    );
  });

  test('a second tap while saving is ignored', () async {
    await signIn();

    final first = preference().set(on: false);
    final second = preference().set(on: true);
    await Future.wait([first, second]);

    expect(repository.calls.whereType<(String, bool)>(), [('season', false)]);
    expect(value(), isFalse);
  });

  test('asking for the value it already has does nothing', () async {
    await signIn();

    await preference().set(on: true);

    expect(repository.calls.whereType<(String, bool)>(), isEmpty);
    expect(toasts(), isEmpty);
  });
}
