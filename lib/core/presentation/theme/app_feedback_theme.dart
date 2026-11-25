import 'package:material_ui/material_ui.dart';

/// Centralized semantic color tokens for feedback UI (snackbars, banners, and alerts).
abstract final class AppFeedbackTheme {
  static const Color successBackgroundLight = Color(0xFFE7F8ED);
  static const Color successBackgroundDark = Color(0xFF14291E);
  static const Color successForegroundLight = Color(0xFF156F35);
  static const Color successForegroundDark = Color(0xFF7CE38B);

  static const Color errorBackgroundLight = Color(0xFFFCE8E6);
  static const Color errorBackgroundDark = Color(0xFF2E1517);
  static const Color errorForegroundLight = Color(0xFFB3261E);
  static const Color errorForegroundDark = Color(0xFFF2B8B5);

  static const Color warningBackgroundLight = Color(0xFFFEF7E0);
  static const Color warningBackgroundDark = Color(0xFF2A200B);
  static const Color warningForegroundLight = Color(0xFF7D5700);
  static const Color warningForegroundDark = Color(0xFFFFD56B);

  static const Color infoBackgroundLight = Color(0xFFE8F0FE);
  static const Color infoBackgroundDark = Color(0xFF121C2B);
  static const Color infoForegroundLight = Color(0xFF0A56D1);
  static const Color infoForegroundDark = Color(0xFFA8C7FA);

  /// Returns the success background for the requested theme brightness.
  static Color successBackgroundFor({required bool isDark}) =>
      isDark ? successBackgroundDark : successBackgroundLight;

  /// Returns the success foreground for the requested theme brightness.
  static Color successForegroundFor({required bool isDark}) =>
      isDark ? successForegroundDark : successForegroundLight;

  /// Returns the warning background for the requested theme brightness.
  static Color warningBackgroundFor({required bool isDark}) =>
      isDark ? warningBackgroundDark : warningBackgroundLight;

  /// Returns the warning foreground for the requested theme brightness.
  static Color warningForegroundFor({required bool isDark}) =>
      isDark ? warningForegroundDark : warningForegroundLight;

  /// Returns the informational foreground for the requested theme brightness.
  static Color infoForegroundFor({required bool isDark}) =>
      isDark ? infoForegroundDark : infoForegroundLight;

  /// Returns the error foreground for the requested theme brightness.
  static Color errorForegroundFor({required bool isDark}) =>
      isDark ? errorForegroundDark : errorForegroundLight;
}
