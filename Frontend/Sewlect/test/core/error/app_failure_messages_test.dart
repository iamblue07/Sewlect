import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/error/app_failure_messages.dart';

import '../../helpers/test_l10n.dart';

void main() {
  test('every failure has its own non-empty message', () {
    const failures = [
      AppFailure.validation(),
      AppFailure.unauthenticated(),
      AppFailure.forbidden(),
      AppFailure.notFound(),
      AppFailure.conflict(),
      AppFailure.contentBlocked(),
      AppFailure.outfitRuleViolation(),
      AppFailure.rateLimited(),
      AppFailure.upstream(),
      AppFailure.unavailable(),
      AppFailure.network(),
      AppFailure.timedOut(),
      AppFailure.unexpected(),
    ];

    final messages = [
      for (final failure in failures) failure.userMessage(testL10n),
    ];

    expect(messages, everyElement(isNotEmpty));
    expect(messages.toSet(), hasLength(failures.length));
  });

  test('a rule violation says the piece does not go with the outfit', () {
    expect(
      const AppFailure.outfitRuleViolation().userMessage(testL10n),
      testL10n.failureOutfitRuleViolation,
    );
  });

  test('the generic message ignores the server message', () {
    expect(
      const AppFailure.notFound(message: 'Product 42 not found')
          .userMessage(testL10n),
      const AppFailure.notFound().userMessage(testL10n),
    );
  });
}
