import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

void main() {
  const colors = SewlectColors();
  final theme = buildSewlectThemeData();

  test('primary is azure and errors are ink', () {
    expect(theme.colorScheme.primary, colors.azure);
    expect(theme.colorScheme.onPrimary, colors.white);
    expect(theme.colorScheme.surface, colors.white);
    expect(theme.colorScheme.onSurface, colors.ink);
    expect(theme.colorScheme.error, colors.ink);
  });

  test('Material gives behaviour, never ripples or highlights', () {
    expect(theme.splashFactory, NoSplash.splashFactory);
    expect(theme.splashColor.a, 0);
    expect(theme.highlightColor.a, 0);
    expect(theme.hoverColor.a, 0);
  });

  test('the light field shows through and the mode is light', () {
    expect(theme.scaffoldBackgroundColor.a, 0);
    expect(theme.brightness, Brightness.light);
  });

  test('text uses the design roles with Inter as the default family', () {
    const text = SewlectTextStyles();
    expect(theme.textTheme.displayLarge?.fontSize, text.display.fontSize);
    expect(theme.textTheme.bodyMedium?.fontFamily, text.body.fontFamily);
    expect(theme.textTheme.bodyMedium?.fontFamily, 'packages/sewlect_ui/Inter');
    expect(theme.textSelectionTheme.cursorColor, colors.azure);
  });

  test('carries the SewlectTheme extension with the blur flag', () {
    expect(theme.extension<SewlectTheme>()?.blurEnabled, isTrue);
    expect(
      buildSewlectThemeData(blurEnabled: false)
          .extension<SewlectTheme>()
          ?.blurEnabled,
      isFalse,
    );
  });
}
