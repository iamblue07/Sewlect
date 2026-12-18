import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/polling/app_foreground_provider.dart';
import 'package:sewlect/core/share/share_sheet_provider.dart';
import 'package:sewlect/features/profile/profile.dart';
import 'package:sewlect/features/tryon/tryon.dart';

import '../../../../helpers/fake_account_repository.dart';
import '../../../../helpers/fake_profile_repository.dart';
import '../../../../helpers/fake_share_sheet.dart';
import '../../../../helpers/fake_tryon.dart';

/// How many times the account was asked to refresh.
int _accountRefreshes = 0;

final class _CountingAccount extends CurrentAccount {
  @override
  Account? build() => testAccount();

  @override
  Future<void> refresh() async {
    _accountRefreshes++;
  }
}

void main() {
  late FakeTryonRepository tryon;
  late FakeTryonImageRepository images;
  late FakePhotoGallery gallery;
  late FakeShareSheet sheet;
  late ValueNotifier<bool> foreground;
  late _CountingAccount account;

  setUp(() {
    _accountRefreshes = 0;
    account = _CountingAccount();
    tryon = FakeTryonRepository();
    images = FakeTryonImageRepository();
    gallery = FakePhotoGallery();
    sheet = FakeShareSheet();
    foreground = ValueNotifier(true);
  });

  final provider = tryonControllerProvider('o1');

  ProviderContainer open(FakeAsync async) {
    final container = ProviderContainer(
      overrides: [
        tryonRepositoryProvider.overrideWithValue(tryon),
        tryonImageRepositoryProvider.overrideWithValue(images),
        photoGalleryProvider.overrideWithValue(gallery),
        shareSheetProvider.overrideWithValue(sheet),
        appForegroundProvider.overrideWithValue(foreground),
        bodyPhotoRepositoryProvider.overrideWithValue(
          FakeBodyPhotoRepository(),
        ),
        currentAccountProvider.overrideWith(() => account),
      ],
    )..listen(provider, (_, _) {});
    async
      ..flushMicrotasks()
      ..elapse(Duration.zero);
    return container;
  }

  void withController(
    void Function(
      FakeAsync async,
      ProviderContainer container,
      TryonController controller,
    )
    body,
  ) {
    fakeAsync((async) {
      final container = open(async);
      body(async, container, container.read(provider.notifier));
      container.dispose();
    });
  }

  void rendering() => tryon.latestHandler = (_) async => testTryonStatus();

  void complete() =>
      tryon.latestHandler = (_) async =>
          testTryonStatus(status: TryonRequestStatus.complete);

  test('opening only looks up the latest try-on', () {
    withController((async, container, _) {
      expect(container.read(provider).phase, const TryonPhase.none());
      expect(tryon.calls, ['latest:o1', 'quota']);
    });
  });

  test('a render that is already there does not ask for the quota', () {
    complete();

    withController((async, container, _) {
      expect(tryon.calls, ['latest:o1']);
    });
  });

  test('a failed lookup behaves like no try-on', () {
    tryon.latestHandler = (_) async => throw const AppFailure.network();

    withController((async, container, _) {
      expect(container.read(provider).phase, const TryonPhase.none());
    });
  });

  test('a render in flight is polled until it completes', () {
    rendering();
    var polls = 0;
    tryon.statusHandler = (_) async => testTryonStatus(
      status: ++polls < 3
          ? TryonRequestStatus.processing
          : TryonRequestStatus.complete,
    );

    withController((async, container, _) {
      expect(container.read(provider).phase, isA<TryonRendering>());

      async.elapse(const Duration(minutes: 1));

      expect(container.read(provider).phase, isA<TryonComplete>());
      expect(tryon.countOf('status:r1'), 3);
    });
  });

  test('polling pauses while hidden or in the background', () {
    rendering();

    withController((async, container, controller) {
      async.elapse(const Duration(seconds: 4));
      final count = tryon.countOf('status:r1');

      controller.setVisible(visible: false);
      async.elapse(const Duration(seconds: 30));
      expect(tryon.countOf('status:r1'), count);

      controller.setVisible(visible: true);
      async.flushMicrotasks();
      expect(tryon.countOf('status:r1'), count + 1);

      foreground.value = false;
      async.elapse(const Duration(seconds: 30));
      expect(tryon.countOf('status:r1'), count + 1);
    });
  });

  test('three failed polls raise the error and polling goes on', () {
    rendering();
    var failing = true;
    tryon.statusHandler = (_) async => failing
        ? throw const AppFailure.upstream()
        : testTryonStatus(completedSteps: 2);

    withController((async, container, _) {
      async.elapse(const Duration(seconds: 3));
      expect(container.read(provider).pollError, isNull);

      async.elapse(const Duration(seconds: 6));
      expect(container.read(provider).pollError, isNotNull);

      failing = false;
      async.elapse(const Duration(seconds: 3));
      expect(container.read(provider).pollError, isNull);
    });
  });

  test('starting submits once and reloads the quota', () {
    withController((async, container, controller) {
      unawaited(controller.start());
      unawaited(controller.start());
      async.flushMicrotasks();

      expect(tryon.countOf('submit:o1:false'), 1);
      expect(tryon.countOf('quota'), 2);
      expect(container.read(provider).phase, isA<TryonRendering>());
      expect(container.read(provider).quota, testQuota);
    });
  });

  test('a redo submits fresh', () {
    complete();

    withController((async, container, controller) {
      unawaited(controller.start(fresh: true));
      async.flushMicrotasks();

      expect(tryon.countOf('submit:o1:true'), 1);
    });
  });

  test('a refused start shows the failure and reloads the quota', () {
    tryon.submitHandler = (_, {required fresh}) async =>
        throw const AppFailure.rateLimited();

    withController((async, container, controller) {
      unawaited(controller.start());
      async.flushMicrotasks();

      expect(container.read(provider).submitting, isFalse);
      expect(container.read(provider).phase, const TryonPhase.none());
      expect(container.read(toastControllerProvider), isNotNull);
      expect(tryon.countOf('quota'), 2);
    });
  });

  group('premium', () {
    test('a refused start because of the free render locks, quietly', () {
      tryon
        ..submitHandler = (_, {required fresh}) async {
          throw const AppFailure.forbidden();
        }
        ..quotaHandler = () async => const TryonQuota(limit: 5, remaining: 5);

      withController((async, container, controller) {
        unawaited(controller.start());
        async.flushMicrotasks();

        final state = container.read(provider);
        expect(state.premiumRequired, isTrue);
        expect(state.submitting, isFalse);
        expect(state.phase, const TryonPhase.none());
        expect(container.read(toastControllerProvider), isEmpty);
        expect(_accountRefreshes, 1);
      });
    });

    test('a quota with the free render back lifts the lock', () {
      tryon.submitHandler = (_, {required fresh}) async =>
          throw const AppFailure.forbidden();

      withController((async, container, controller) {
        unawaited(controller.start());
        async.flushMicrotasks();
        expect(container.read(provider).premiumRequired, isTrue);

        tryon.quotaHandler = () async => const TryonQuota(
          limit: 5,
          remaining: 5,
          freeTryonAvailable: true,
        );
        unawaited(controller.loadQuota());
        async.flushMicrotasks();

        expect(container.read(provider).premiumRequired, isFalse);
      });
    });

    test('a render that ends refreshes the quota and the account', () {
      rendering();
      tryon.statusHandler = (_) async =>
          testTryonStatus(status: TryonRequestStatus.failed);

      withController((async, container, _) {
        async.elapse(const Duration(seconds: 10));

        // The open found it in flight, so the quota was not asked for yet.
        expect(container.read(provider).phase, const TryonPhase.failed());
        expect(tryon.countOf('quota'), 1);
        expect(_accountRefreshes, 1);
      });
    });
  });

  test('retry repeats a failed redo as fresh', () {
    complete();
    tryon.submitHandler = (_, {required fresh}) async =>
        testTryonStatus(status: TryonRequestStatus.failed);

    withController((async, container, controller) {
      unawaited(controller.start(fresh: true));
      async.flushMicrotasks();
      unawaited(controller.retry());
      async.flushMicrotasks();

      expect(tryon.countOf('submit:o1:true'), 2);
      expect(tryon.countOf('submit:o1:false'), 0);
    });
  });

  test('retry after reopening a failed render is not fresh', () {
    tryon.latestHandler = (_) async =>
        testTryonStatus(status: TryonRequestStatus.failed);

    withController((async, container, controller) {
      unawaited(controller.retry());
      async.flushMicrotasks();

      expect(tryon.countOf('submit:o1:false'), 1);
    });
  });

  test('share takes the file type from the downloaded image', () {
    complete();
    images.downloadHandler = (_) async =>
        TryonImage(bytes: testPngBytes, mimeType: 'image/jpeg');

    withController((async, container, controller) {
      unawaited(controller.share(text: 'Look', subject: 'Outfit'));
      async.flushMicrotasks();

      expect(sheet.sharedFiles.single.name, 'sewlect-tryon.jpg');
      expect(sheet.sharedFiles.single.mimeType, 'image/jpeg');
    });
  });

  test('saving downloads the render into the gallery', () {
    complete();

    withController((async, container, controller) {
      unawaited(controller.save());
      async.flushMicrotasks();

      expect(images.downloads, [testResultUrl]);
      expect(gallery.saved, ['sewlect-tryon-r1']);
      expect(container.read(provider).saving, isFalse);
    });
  });

  test('an expired link is refetched once', () {
    complete();
    final fresh = Uri.parse('https://storage.test/fresh.png');
    images.downloadHandler = (url) async =>
        url == testResultUrl ? throw const AppFailure.forbidden() : testImage;
    tryon.statusHandler = (_) async => testTryonStatus(
      status: TryonRequestStatus.complete,
      resultImageUrl: fresh,
    );

    withController((async, container, controller) {
      unawaited(controller.save());
      async.flushMicrotasks();

      expect(images.downloads, [testResultUrl, fresh]);
      expect(tryon.countOf('status:r1'), 1);
      expect(gallery.saved, hasLength(1));
    });
  });

  test('sharing sends the image with the text', () {
    complete();

    withController((async, container, controller) {
      unawaited(controller.share(text: 'Look', subject: 'Outfit'));
      async.flushMicrotasks();

      final shared = sheet.sharedFiles.single;
      expect(shared.name, 'sewlect-tryon.png');
      expect(shared.mimeType, 'image/png');
      expect(shared.text, 'Look');
      expect(shared.subject, 'Outfit');
    });
  });

  test('a broken result image is refetched once, then reported', () {
    complete();
    tryon.statusHandler = (_) async =>
        testTryonStatus(status: TryonRequestStatus.complete);

    withController((async, container, controller) {
      unawaited(controller.resultImageUnavailable(testResultUrl));
      async.flushMicrotasks();
      expect(container.read(provider).resultImageFailed, isFalse);

      unawaited(controller.resultImageUnavailable(testResultUrl));
      async.flushMicrotasks();
      expect(container.read(provider).resultImageFailed, isTrue);
      expect(tryon.countOf('status:r1'), 1);
    });
  });

  test('polls every 3 s, then every 10 s after a minute', () {
    rendering();

    withController((async, _, _) {
      async.elapse(const Duration(seconds: 60));
      final early = tryon.countOf('status:r1');
      async.elapse(const Duration(seconds: 60));

      expect(early, inInclusiveRange(20, 21));
      expect(tryon.countOf('status:r1') - early, inInclusiveRange(5, 7));
    });
  });

  test('a failed render stops the polling', () {
    rendering();
    tryon.statusHandler = (_) async =>
        testTryonStatus(status: TryonRequestStatus.failed);

    withController((async, container, _) {
      async.elapse(const Duration(minutes: 1));

      expect(container.read(provider).phase, const TryonPhase.failed());
      expect(tryon.countOf('status:r1'), 1);
    });
  });

  test('an unreadable quota stays unknown', () {
    tryon.quotaHandler = () async => throw const AppFailure.unavailable();

    withController((async, container, controller) {
      unawaited(controller.loadQuota());
      async.flushMicrotasks();

      expect(container.read(provider).quota, isNull);
    });
  });

  test('a refused gallery write and share raise toasts', () {
    complete();
    gallery.failure = const AppFailure.forbidden();

    withController((async, container, controller) {
      unawaited(controller.save());
      async.flushMicrotasks();
      expect(container.read(toastControllerProvider), isNotNull);
      expect(container.read(provider).saving, isFalse);

      sheet.failure = const AppFailure.unexpected();
      unawaited(controller.share(text: 'Look', subject: 'Outfit'));
      async.flushMicrotasks();
      expect(container.read(provider).sharing, isFalse);
    });
  });

  test('disposing stops the polling', () {
    rendering();

    fakeAsync((async) {
      open(async).dispose();
      final count = tryon.calls.length;
      async.elapse(const Duration(minutes: 1));

      expect(tryon.calls, hasLength(count));
    });
  });
}
