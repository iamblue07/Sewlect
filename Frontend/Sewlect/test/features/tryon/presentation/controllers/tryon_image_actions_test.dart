import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/features/tryon/presentation/controllers/tryon_image_actions.dart';
import 'package:sewlect/features/tryon/presentation/controllers/tryon_viewer_controller.dart';
import 'package:sewlect/features/tryon/tryon.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_share_sheet.dart';
import '../../../../helpers/fake_tryon.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  late FakeTryonRepository tryon;
  late FakeTryonImageRepository images;
  late FakePhotoGallery gallery;
  late FakeShareSheet sheet;
  late ProviderContainer container;
  late int expired;
  late int refreshed;

  setUp(() async {
    tryon = FakeTryonRepository();
    images = FakeTryonImageRepository();
    gallery = FakePhotoGallery();
    sheet = FakeShareSheet();
    expired = 0;
    refreshed = 0;
    container = await testContainer(
      tryon: tryon,
      tryonImages: images,
      gallery: gallery,
      share: sheet,
    );
  });

  TryonImageActions actions() => container.read(tryonImageActionsProvider);

  TryonImageSource source() => TryonImageSource(
    requestId: 'r1',
    url: testResultUrl,
    refresh: () async {
      refreshed++;
      return Uri.parse('https://storage.test/fresh.png');
    },
    onExpired: () => expired++,
    isActive: () => true,
  );

  List<String> toasts() => [
    for (final toast in container.read(toastControllerProvider))
      toast.message(testL10n),
  ];

  test('save writes the download to the gallery', () async {
    await actions().save(source());

    expect(images.downloads, [testResultUrl]);
    expect(gallery.saved, ['sewlect-tryon-r1']);
    expect(toasts(), [testL10n.tryonSaved]);
  });

  test('a refused gallery write says so', () async {
    gallery.failure = const AppFailure.forbidden();

    await actions().save(source());

    expect(toasts(), [testL10n.tryonSaveFailed]);
  });

  test('share hands the file and the message to the sheet', () async {
    await actions().share(source(), text: 'Look', subject: 'An outfit');

    final shared = sheet.sharedFiles.single;
    expect(shared.name, 'sewlect-tryon.png');
    expect(shared.text, 'Look');
    expect(shared.subject, 'An outfit');
  });

  test('an expired link is renewed once, then reported', () async {
    images.downloadHandler = (_) async => throw const AppFailure.forbidden();

    await actions().save(source());

    expect(images.downloads, hasLength(2));
    expect(refreshed, 1);
    expect(expired, 1);
    expect(gallery.saved, isEmpty);
    expect(toasts(), hasLength(1));
  });

  test('the viewer saves and shares without an outfit message', () async {
    final provider = tryonViewerControllerProvider(
      testTryonSummary('r9', outfitId: null),
    );
    container.listen(provider, (_, _) {});
    final controller = container.read(provider.notifier);

    await controller.save();
    await controller.share();

    expect(gallery.saved, ['sewlect-tryon-r9']);
    expect(sheet.sharedFiles.single.text, isNull);
    expect(container.read(provider).saving, isFalse);
    expect(container.read(provider).sharing, isFalse);
  });

  test('the viewer renews an expired image once', () async {
    final summary = testTryonSummary('r9');
    final provider = tryonViewerControllerProvider(summary);
    container.listen(provider, (_, _) {});
    tryon.statusHandler = (_) async =>
        testTryonStatus(requestId: 'r9', status: TryonRequestStatus.complete);
    final controller = container.read(provider.notifier);

    await controller.imageUnavailable(summary.imageUrl);

    expect(container.read(provider).imageUrl, testResultUrl);

    await controller.imageUnavailable(testResultUrl);

    expect(container.read(provider).imageFailed, isTrue);
    expect(tryon.countOf('status:r9'), 1);
  });
}
