import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/features/outfit/outfit.dart';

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

  test('a failure toasts', () async {
    final sheet = FakeShareSheet()..failure = const AppFailure.unexpected();
    final container = await testContainer(share: sheet);

    await container.read(outfitSharerProvider).share('o1', testL10n);

    expect(container.read(toastControllerProvider), hasLength(1));
  });
}
