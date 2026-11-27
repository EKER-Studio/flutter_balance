import 'package:material_ui/material_ui.dart';

/// Centralized color tokens for the six WHO BMI categories.
///
/// The clinical BMI scale keeps its own palette instead of reusing the
/// feedback tokens: six categories need six distinguishable accents, and the
/// warm end of the scale must stay recognizable next to the primary brand blue.
/// Every foreground/background pair meets WCAG AA contrast in both themes.
abstract final class AppBmiTheme {
  static const Color underweightBackgroundLight = Color(0xFFE8F0FE);
  static const Color underweightBackgroundDark = Color(0xFF121C2B);
  static const Color underweightForegroundLight = Color(0xFF0A56D1);
  static const Color underweightForegroundDark = Color(0xFFA8C7FA);

  static const Color normalBackgroundLight = Color(0xFFE7F8ED);
  static const Color normalBackgroundDark = Color(0xFF14291E);
  static const Color normalForegroundLight = Color(0xFF156F35);
  static const Color normalForegroundDark = Color(0xFF7CE38B);

  static const Color overweightBackgroundLight = Color(0xFFFFF3D6);
  static const Color overweightBackgroundDark = Color(0xFF2A200B);
  static const Color overweightForegroundLight = Color(0xFF8A5200);
  static const Color overweightForegroundDark = Color(0xFFFFD56B);

  static const Color obeseClass1BackgroundLight = Color(0xFFFFE8D6);
  static const Color obeseClass1BackgroundDark = Color(0xFF2E1A0B);
  static const Color obeseClass1ForegroundLight = Color(0xFFA84400);
  static const Color obeseClass1ForegroundDark = Color(0xFFFFB77A);

  static const Color obeseClass2BackgroundLight = Color(0xFFFCE8E6);
  static const Color obeseClass2BackgroundDark = Color(0xFF2E1517);
  static const Color obeseClass2ForegroundLight = Color(0xFFB3261E);
  static const Color obeseClass2ForegroundDark = Color(0xFFF2B8B5);

  static const Color obeseClass3BackgroundLight = Color(0xFFF6E3EC);
  static const Color obeseClass3BackgroundDark = Color(0xFF2A121C);
  static const Color obeseClass3ForegroundLight = Color(0xFF7A1F45);
  static const Color obeseClass3ForegroundDark = Color(0xFFF0A6C2);

  static const Color underweightAccentLight = Color(0xFF005BDE);
  static const Color normalAccentLight = Color(0xFF2E9E5B);
  static const Color overweightAccentLight = Color(0xFFC77F00);
  static const Color obeseClass1AccentLight = Color(0xFFE56F1A);
  static const Color obeseClass2AccentLight = Color(0xFFD93E36);
  static const Color obeseClass3AccentLight = Color(0xFFA83F6B);

  static Color underweightBackgroundFor({required bool isDark}) =>
      isDark ? underweightBackgroundDark : underweightBackgroundLight;

  static Color underweightForegroundFor({required bool isDark}) =>
      isDark ? underweightForegroundDark : underweightForegroundLight;

  static Color normalBackgroundFor({required bool isDark}) =>
      isDark ? normalBackgroundDark : normalBackgroundLight;

  static Color normalForegroundFor({required bool isDark}) =>
      isDark ? normalForegroundDark : normalForegroundLight;

  static Color overweightBackgroundFor({required bool isDark}) =>
      isDark ? overweightBackgroundDark : overweightBackgroundLight;

  static Color overweightForegroundFor({required bool isDark}) =>
      isDark ? overweightForegroundDark : overweightForegroundLight;

  static Color obeseClass1BackgroundFor({required bool isDark}) =>
      isDark ? obeseClass1BackgroundDark : obeseClass1BackgroundLight;

  static Color obeseClass1ForegroundFor({required bool isDark}) =>
      isDark ? obeseClass1ForegroundDark : obeseClass1ForegroundLight;

  static Color obeseClass2BackgroundFor({required bool isDark}) =>
      isDark ? obeseClass2BackgroundDark : obeseClass2BackgroundLight;

  static Color obeseClass2ForegroundFor({required bool isDark}) =>
      isDark ? obeseClass2ForegroundDark : obeseClass2ForegroundLight;

  static Color obeseClass3BackgroundFor({required bool isDark}) =>
      isDark ? obeseClass3BackgroundDark : obeseClass3BackgroundLight;

  static Color obeseClass3ForegroundFor({required bool isDark}) =>
      isDark ? obeseClass3ForegroundDark : obeseClass3ForegroundLight;
}
