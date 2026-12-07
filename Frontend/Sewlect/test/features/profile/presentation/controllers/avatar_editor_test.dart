import 'dart:async';
import 'dart:typed_data';
import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/features/profile/profile.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_account_repository.dart';
import '../../../../helpers/fake_avatar.dart';
import '../../../../helpers/fake_photo_picker.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  final photo = Uint8List.fromList([1, 2, 3]);
  const region = Rect.fromLTWH(10, 20, 300, 300);

  late FakeAvatarRepository avatars;
  late FakeAvatarCropper cropper;
  late FakeAccountRepository accounts;
  late FakePhotoPicker picker;
  late ProviderContainer container;

  setUp(() {
    avatars = FakeAvatarRepository();
    cropper = FakeAvatarCropper();
    accounts = FakeAccountRepository();
    picker = FakePhotoPicker();
  });

  AvatarEditor editorOf() => container.read(avatarEditorProvider.notifier);

  Future<AvatarEditor> open() async {
    container = await testContainer(
      avatars: avatars,
      avatarCropper: cropper,
      accounts: accounts,
      picker: picker,
    );
    await container
        .read(sessionControllerProvider.notifier)
        .establish(storedPair);
    container
      ..listen(avatarEditorProvider, (_, _) {})
      ..listen(currentAccountProvider, (_, _) {});
    await container.read(currentAccountProvider.future);
    return editorOf();
  }

  List<String> toasts() => [
    for (final toast in container.read(toastControllerProvider))
      toast.message(testL10n),
  ];

  test(
    'uploads the cropped picture, refreshes the account and tells',
    () async {
      final editor = await open();
      final calls = accounts.calls;

      final saved = await editor.upload(photo, region);

      expect(saved, isTrue);
      expect(cropper.regions, [region]);
      expect(avatars.uploads, [cropper.output]);
      expect(accounts.calls, greaterThan(calls));
      expect(toasts(), [testL10n.avatarUpdated]);
      expect(container.read(avatarEditorProvider), isFalse);
    },
  );

  test('is busy from the first moment until the account is fresh', () async {
    final refreshing = Completer<Account>();
    final editor = await open();
    accounts.answer = () => refreshing.future;

    final saving = editor.upload(photo, region);
    await Future<void>.delayed(Duration.zero);

    expect(container.read(avatarEditorProvider), isTrue);
    expect(await editor.upload(photo, region), isFalse);

    refreshing.complete(testAccount());
    await saving;

    expect(container.read(avatarEditorProvider), isFalse);
    expect(avatars.uploads, hasLength(1));
  });

  test('a failed upload tells and leaves the account alone', () async {
    avatars.failure = const AppFailure.network();
    final editor = await open();
    final calls = accounts.calls;

    final saved = await editor.upload(photo, region);

    expect(saved, isFalse);
    expect(accounts.calls, calls);
    expect(container.read(toastControllerProvider), hasLength(1));
    expect(container.read(avatarEditorProvider), isFalse);
  });

  test('removing deletes the picture, refreshes and tells', () async {
    final editor = await open();
    final calls = accounts.calls;

    await editor.remove();

    expect(avatars.removals, 1);
    expect(accounts.calls, greaterThan(calls));
    expect(toasts(), [testL10n.avatarRemoved]);
    expect(container.read(avatarEditorProvider), isFalse);
  });

  test('a failed removal tells', () async {
    avatars.failure = const AppFailure.network();
    final editor = await open();

    await editor.remove();

    expect(avatars.removals, 0);
    expect(container.read(toastControllerProvider), hasLength(1));
  });

  test('pick returns the photo, and says when it cannot be used', () async {
    final editor = await open();

    expect(await editor.pick(PhotoSource.camera), isNotNull);
    expect(picker.picks, [PhotoSource.camera]);

    picker.answer = (_) async =>
        throw const UnreadablePhotoException('unreadable');

    expect(await editor.pick(PhotoSource.gallery), isNull);
    expect(toasts(), [testL10n.onboardingPhotoUnreadable]);
  });

  test('a picture that will not load reads the account once', () async {
    final editor = await open();
    final calls = accounts.calls;
    final updatedAt = DateTime.utc(2026, 12, 6, 10);

    await editor.imageUnavailable(updatedAt);
    await editor.imageUnavailable(updatedAt);

    expect(accounts.calls, calls + 1);

    await editor.imageUnavailable(updatedAt.add(const Duration(hours: 1)));

    expect(accounts.calls, calls + 2);
  });

  group('cache key', () {
    final updatedAt = DateTime.utc(2026, 12, 6, 10);

    test('follows the person and the time of the last change', () {
      expect(
        avatarCacheKey('u1', updatedAt),
        'avatar-u1-${updatedAt.millisecondsSinceEpoch}',
      );
      expect(
        avatarCacheKey('u1', updatedAt.add(const Duration(seconds: 1))),
        isNot(avatarCacheKey('u1', updatedAt)),
      );
      expect(
        avatarCacheKey('u2', updatedAt),
        isNot(avatarCacheKey('u1', updatedAt)),
      );
    });

    test('the real factory caches by that key, not by the signed link', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final factory = container.read(avatarImageFactoryProvider);
      final avatar = Avatar(
        url: Uri.parse('https://r2.test/avatar?signature=abc'),
        updatedAt: updatedAt,
      );

      final provider = factory(avatar, 'u1') as CachedNetworkImageProvider;

      expect(provider.cacheKey, avatarCacheKey('u1', updatedAt));
      expect(provider.url, avatar.url.toString());
    });
  });
}
