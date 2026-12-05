import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/core/session/signed_out_reason.dart';
import 'package:sewlect/features/profile/profile.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_account_repository.dart';
import '../../../../helpers/fake_photo_picker.dart';
import '../../../../helpers/fake_profile_repository.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  final front = Uri.parse('https://r2.test/front');
  final uploaded = Uri.parse('https://r2.test/p');

  late FakeBodyPhotoRepository photos;
  late FakePhotoPicker picker;
  late FakeAccountRepository accounts;
  late ProviderContainer container;

  setUp(() {
    photos = FakeBodyPhotoRepository()
      ..stored = [BodyPhoto(type: PhotoType.front, downloadUrl: front)];
    picker = FakePhotoPicker();
    accounts = FakeAccountRepository();
  });

  Future<BodyPhotos> open() async {
    container = await testContainer(
      photos: photos,
      picker: picker,
      accounts: accounts,
    );
    await container
        .read(sessionControllerProvider.notifier)
        .establish(storedPair);
    container
      ..listen(bodyPhotosProvider, (_, _) {})
      ..listen(currentAccountProvider, (_, _) {});
    await container.read(bodyPhotosProvider.future);
    await container.read(currentAccountProvider.future);
    final controller = container.read(bodyPhotosProvider.notifier);
    return controller;
  }

  List<String> toasts() => [
    for (final toast in container.read(toastControllerProvider))
      toast.message(testL10n),
  ];

  test('lists the photos', () async {
    await open();

    expect(container.read(bodyPhotosProvider).value?.front, front);
    expect(container.read(bodyPhotosProvider).value?.back, isNull);
  });

  test('replacing shows the new photo, tells and refreshes', () async {
    final controller = await open();
    final accountCalls = accounts.calls;

    await controller.replaceFrom(PhotoType.back, PhotoSource.gallery);

    final state = container.read(bodyPhotosProvider).requireValue;
    expect(state.back, uploaded);
    expect(state.replacing, isNull);
    expect(picker.picks, [PhotoSource.gallery]);
    expect(photos.uploads.single.$1, PhotoType.back);
    expect(toasts(), [testL10n.profilePhotoUpdated]);
    expect(accounts.calls, greaterThan(accountCalls));
  });

  test('marks the slot busy while it uploads', () async {
    final picking = Completer<Uint8List?>();
    picker.answer = (_) => picking.future;
    final controller = await open();

    final replacing = controller.replaceFrom(
      PhotoType.front,
      PhotoSource.camera,
    );

    expect(
      container.read(bodyPhotosProvider).value?.replacing,
      PhotoType.front,
    );

    picking.complete(null);
    await replacing;

    expect(container.read(bodyPhotosProvider).value?.replacing, isNull);
    expect(photos.uploads, isEmpty);
    expect(toasts(), isEmpty);
  });

  test('a failed upload keeps the old photo and tells', () async {
    photos.uploadFailure = const AppFailure.network();
    final controller = await open();

    await controller.replaceFrom(PhotoType.front, PhotoSource.gallery);

    expect(container.read(bodyPhotosProvider).value?.front, front);
    expect(container.read(bodyPhotosProvider).value?.replacing, isNull);
    expect(container.read(toastControllerProvider), hasLength(1));
  });

  test('an unreadable photo says so', () async {
    picker.answer = (_) async =>
        throw const UnreadablePhotoException('unreadable');
    final controller = await open();

    await controller.replaceFrom(PhotoType.front, PhotoSource.gallery);

    expect(toasts(), [testL10n.onboardingPhotoUnreadable]);
  });

  test('an expired link lists the photos again only once', () async {
    final controller = await open();
    final renewed = Uri.parse('https://r2.test/renewed');
    photos.stored = [BodyPhoto(type: PhotoType.front, downloadUrl: renewed)];
    final calls = photos.listCalls;

    await controller.photoUnavailable(front);

    expect(container.read(bodyPhotosProvider).value?.front, renewed);

    await controller.photoUnavailable(renewed);

    expect(photos.listCalls, calls + 1);
  });

  test('a photo picked before signing out is not uploaded', () async {
    final picking = Completer<Uint8List?>();
    picker.answer = (_) => picking.future;
    final controller = await open();
    final replacing = controller.replaceFrom(
      PhotoType.front,
      PhotoSource.camera,
    );

    await container
        .read(sessionControllerProvider.notifier)
        .end(reason: SignedOutReason.signedOutByUser);
    await Future<void>.delayed(Duration.zero);
    picking.complete(Uint8List.fromList([1]));
    await replacing;

    expect(photos.uploads, isEmpty);
    expect(container.read(bodyPhotosProvider).value?.urls, isEmpty);
    expect(toasts(), isEmpty);
  });

  test('nothing is kept after signing out', () async {
    await open();

    await container
        .read(sessionControllerProvider.notifier)
        .end(reason: SignedOutReason.signedOutByUser);
    await Future<void>.delayed(Duration.zero);

    expect(container.read(bodyPhotosProvider).value?.urls, isEmpty);
  });
}
