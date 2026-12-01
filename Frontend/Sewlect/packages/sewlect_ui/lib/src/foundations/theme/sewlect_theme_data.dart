import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/src/foundations/sewlect_package.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_theme.dart';

ThemeData buildSewlectThemeData({bool blurEnabled = true}) {
  final tokens = SewlectTheme(blurEnabled: blurEnabled);
  final colors = tokens.colors;
  final text = tokens.text;
  return ThemeData(
    brightness: Brightness.light,
    colorScheme: ColorScheme.light(
      primary: colors.azure,
      onPrimary: colors.white,
      secondary: colors.azure,
      onSecondary: colors.white,
      surface: colors.white,
      onSurface: colors.ink,
      error: colors.ink,
      onError: colors.white,
    ),
    fontFamily: text.inter,
    package: sewlectUiPackage,
    textTheme: TextTheme(
      displayLarge: text.display,
      displayMedium: text.display,
      displaySmall: text.display,
      headlineLarge: text.headline,
      headlineMedium: text.headline,
      headlineSmall: text.headline,
      titleLarge: text.title,
      titleMedium: text.titleSmall,
      titleSmall: text.titleSmall,
      bodyLarge: text.bodyLarge,
      bodyMedium: text.body,
      bodySmall: text.label,
      labelLarge: text.labelStrong,
      labelMedium: text.label,
      labelSmall: text.caption,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: colors.azure,
      selectionColor: colors.seam,
      selectionHandleColor: colors.azure,
    ),
    iconTheme: IconThemeData(color: colors.ink),
    splashFactory: NoSplash.splashFactory,
    splashColor: colors.transparent,
    highlightColor: colors.transparent,
    hoverColor: colors.transparent,
    scaffoldBackgroundColor: colors.transparent,
    canvasColor: colors.transparent,
    extensions: [tokens],
  );
}
