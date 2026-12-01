import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/error/app_failure_messages.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/feedback/toast_tone.dart';

import '../../helpers/test_l10n.dart';

void main() {
  test('queues toasts in order with unique ids', () {
    final container = ProviderContainer.test();
    container.read(toastControllerProvider.notifier)
      ..show((_) => 'Saved')
      ..show((_) => 'Copied');

    final queue = container.read(toastControllerProvider);

    expect(queue.map((t) => t.message(testL10n)), ['Saved', 'Copied']);
    expect(queue.map((t) => t.id).toSet(), hasLength(2));
    expect(queue.first.tone, ToastTone.info);
  });

  test('a failure resolves to its generic message in the error tone', () {
    final container = ProviderContainer.test();
    const failure = AppFailure.rateLimited(
      correlationId: 'abc',
      message: 'Server text',
    );

    container.read(toastControllerProvider.notifier).showFailure(failure);

    final toast = container.read(toastControllerProvider).single;
    expect(toast.message(testL10n), failure.userMessage(testL10n));
    expect(toast.tone, ToastTone.error);
    expect(toast.correlationId, 'abc');
  });

  test('dismiss removes only that toast', () {
    final container = ProviderContainer.test();
    final controller = container.read(toastControllerProvider.notifier)
      ..show((_) => 'First')
      ..show((_) => 'Second');
    final firstId = container.read(toastControllerProvider).first.id;

    controller.dismiss(firstId);

    expect(
      container.read(toastControllerProvider).map((t) => t.message(testL10n)),
      ['Second'],
    );
  });
}
