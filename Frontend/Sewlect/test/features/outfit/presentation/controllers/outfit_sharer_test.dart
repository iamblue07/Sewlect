import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/config/app_environment.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect/features/outfit/presentation/controllers/outfit_sharer.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_share_sheet.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  test('shares one text with the outfit link', () async {
    final sheet = FakeShareSheet();
    final container = await testContainer(share: sheet);

    await container.read(outfitSharerProvider).share('o1', testL10n);

    expect(sheet.shared, [
      (
        text: testL10n.outfitShareText('https://share.test/o/o1'),
        subject: testL10n.outfitShareSubject,
      ),
    ]);
    expect(container.read(toastControllerProvider), isEmpty);
  });

  test('the dev share base URL leads to the local share page', () async {
    final values = jsonDecode(
      File('env/dev.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final container = await testContainer();
    final sharer = OutfitSharer(
      sheet: FakeShareSheet(),
      shareBaseUrl: Uri.parse(values[AppEnvironment.shareBaseUrlKey] as String),
      toasts: container.read(toastControllerProvider.notifier),
    );

    expect(sharer.linkTo('o1'), Uri.parse('http://10.0.2.2:8080/o/o1'));
  });

  test('a failure toasts', () async {
    final sheet = FakeShareSheet()..failure = const AppFailure.unexpected();
    final container = await testContainer(share: sheet);

    await container.read(outfitSharerProvider).share('o1', testL10n);

    expect(container.read(toastControllerProvider), hasLength(1));
  });
}
