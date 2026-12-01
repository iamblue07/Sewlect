import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

void main() {
  Future<SewlectTheme> resolve(
    WidgetTester tester, {
    required bool highContrast,
    bool blurEnabled = true,
  }) async {
    late SewlectTheme resolved;
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(highContrast: highContrast),
        child: Theme(
          data: buildSewlectThemeData(blurEnabled: blurEnabled),
          child: Builder(
            builder: (context) {
              resolved = context.sewlect;
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
    return resolved;
  }

  testWidgets('blur is on by default', (tester) async {
    final theme = await resolve(tester, highContrast: false);
    expect(theme.blurEnabled, isTrue);
  });

  testWidgets('blur follows the platform high-contrast request', (
    tester,
  ) async {
    final theme = await resolve(tester, highContrast: true);
    expect(theme.blurEnabled, isFalse);
  });

  testWidgets('tests can turn blur off through the theme', (tester) async {
    final theme = await resolve(
      tester,
      highContrast: false,
      blurEnabled: false,
    );
    expect(theme.blurEnabled, isFalse);
  });
}
