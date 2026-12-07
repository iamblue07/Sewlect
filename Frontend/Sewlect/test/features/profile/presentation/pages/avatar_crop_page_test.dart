import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/features/profile/profile.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_avatar.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  late FakeAvatarRepository avatars;
  late FakeAvatarCropper cropper;
  late ProviderContainer container;
  late int closed;

  Future<Uint8List> png(WidgetTester tester, int width, int height) async {
    final bytes = await tester.runAsync(() async {
      final recorder = ui.PictureRecorder();
      ui.Canvas(recorder).drawRect(
        Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
        ui.Paint()..color = const Color(0xFF7FA6FF),
      );
      final image = await recorder.endRecording().toImage(width, height);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data!.buffer.asUint8List();
    });
    return bytes!;
  }

  Future<void> pumpPage(WidgetTester tester, Uint8List photo) async {
    usePhoneView(tester);
    avatars = FakeAvatarRepository();
    cropper = FakeAvatarCropper();
    closed = 0;
    container = await testContainer(avatars: avatars, avatarCropper: cropper);
    await tester.runAsync(
      () => container
          .read(sessionControllerProvider.notifier)
          .establish(storedPair),
    );
    await tester.pumpWidget(
      pageHarness(
        container,
        Material(
          type: MaterialType.transparency,
          child: AvatarCropPage(photo: photo, onClose: () => closed++),
        ),
        disableAnimations: true,
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('crops the middle square of a wide photo to start with', (
    tester,
  ) async {
    await pumpPage(tester, await png(tester, 400, 200));

    await tester.tap(find.text(testL10n.avatarCropUse));
    await tester.pumpAndSettle();

    final region = cropper.regions.single;
    expect(region.width, closeTo(200, 0.5));
    expect(region.height, closeTo(200, 0.5));
    expect(region.left, closeTo(100, 0.5));
    expect(region.top, closeTo(0, 0.5));
  });

  testWidgets('crops the middle square of a tall photo to start with', (
    tester,
  ) async {
    await pumpPage(tester, await png(tester, 200, 400));

    await tester.tap(find.text(testL10n.avatarCropUse));
    await tester.pumpAndSettle();

    final region = cropper.regions.single;
    expect(region.width, closeTo(200, 0.5));
    expect(region.left, closeTo(0, 0.5));
    expect(region.top, closeTo(100, 0.5));
  });

  testWidgets('uploads the cropped picture and closes', (tester) async {
    await pumpPage(tester, await png(tester, 300, 300));

    await tester.tap(find.text(testL10n.avatarCropUse));
    await tester.pumpAndSettle();

    expect(avatars.uploads, [cropper.output]);
    expect(closed, 1);
    expect(
      container.read(toastControllerProvider).map((t) => t.message(testL10n)),
      [testL10n.avatarUpdated],
    );
  });

  testWidgets('a failed upload stays on the page', (tester) async {
    await pumpPage(tester, await png(tester, 300, 300));
    avatars.failure = const AppFailure.network();

    await tester.tap(find.text(testL10n.avatarCropUse));
    await tester.pumpAndSettle();

    expect(closed, 0);
    expect(avatars.uploads, isEmpty);
    expect(find.text(testL10n.avatarCropUse), findsOneWidget);
  });

  testWidgets('cancel leaves without uploading', (tester) async {
    await pumpPage(tester, await png(tester, 300, 300));

    await tester.tap(find.text(testL10n.avatarCropCancel));
    await tester.pumpAndSettle();

    expect(closed, 1);
    expect(avatars.uploads, isEmpty);
    expect(cropper.regions, isEmpty);
  });

  testWidgets('the crop window and zoom are named for screen readers', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpPage(tester, await png(tester, 300, 300));

    expect(
      find.bySemanticsLabel(testL10n.avatarCropWindowLabel),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel(testL10n.avatarCropZoomLabel), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('an unreadable photo closes the page and says so', (
    tester,
  ) async {
    await pumpPage(tester, Uint8List.fromList([1, 2, 3]));

    expect(closed, 1);
    expect(
      container.read(toastControllerProvider).map((t) => t.message(testL10n)),
      [testL10n.onboardingPhotoUnreadable],
    );
  });
}
