import 'package:material_ui/material_ui.dart';
import 'package:balance/core/presentation/theme/app_bmi_theme.dart';
import 'package:balance/l10n/localizations.dart';
import 'package:balance/features/weight/domain/bmi_category.dart';

/// A set of localized display helpers for [BmiCategory].
extension BmiCategoryX on BmiCategory {
  /// Returns the user-facing label for this category using [l10n].
  String localizedName(AppLocalizations l10n) {
    return switch (this) {
      BmiCategory.underweight => l10n.bmiCategoryUnderweight,
      BmiCategory.normal => l10n.bmiCategoryNormal,
      BmiCategory.overweight => l10n.bmiCategoryOverweight,
      BmiCategory.obeseClass1 => l10n.bmiCategoryObeseClass1,
      BmiCategory.obeseClass2 => l10n.bmiCategoryObeseClass2,
      BmiCategory.obeseClass3 => l10n.bmiCategoryObeseClass3,
    };
  }

  /// Returns the category-specific foreground color for the active theme.
  Color baseColor({required bool isDark}) {
    return switch (this) {
      BmiCategory.underweight => AppBmiTheme.underweightForegroundFor(
        isDark: isDark,
      ),
      BmiCategory.normal => AppBmiTheme.normalForegroundFor(isDark: isDark),
      BmiCategory.overweight => AppBmiTheme.overweightForegroundFor(
        isDark: isDark,
      ),
      BmiCategory.obeseClass1 => AppBmiTheme.obeseClass1ForegroundFor(
        isDark: isDark,
      ),
      BmiCategory.obeseClass2 => AppBmiTheme.obeseClass2ForegroundFor(
        isDark: isDark,
      ),
      BmiCategory.obeseClass3 => AppBmiTheme.obeseClass3ForegroundFor(
        isDark: isDark,
      ),
    };
  }

  /// Returns the theme-aware background fill color for a category chip.
  Color chipBackgroundColor({required bool isDark}) {
    return switch (this) {
      BmiCategory.underweight => AppBmiTheme.underweightBackgroundFor(
        isDark: isDark,
      ),
      BmiCategory.normal => AppBmiTheme.normalBackgroundFor(isDark: isDark),
      BmiCategory.overweight => AppBmiTheme.overweightBackgroundFor(
        isDark: isDark,
      ),
      BmiCategory.obeseClass1 => AppBmiTheme.obeseClass1BackgroundFor(
        isDark: isDark,
      ),
      BmiCategory.obeseClass2 => AppBmiTheme.obeseClass2BackgroundFor(
        isDark: isDark,
      ),
      BmiCategory.obeseClass3 => AppBmiTheme.obeseClass3BackgroundFor(
        isDark: isDark,
      ),
    };
  }

  /// Returns the text/icon color for a category chip, adapting to [isDark].
  Color chipContentColor({required bool isDark}) {
    return baseColor(isDark: isDark);
  }

  /// Returns the saturated fill used for graphical BMI spectrum segments.
  ///
  /// Text tokens are intentionally darker for WCAG contrast on pale chips; the
  /// spectrum bar has no text and needs vivid, adjacent hues instead.
  Color spectrumColor({required bool isDark}) {
    if (isDark) return baseColor(isDark: true);

    return switch (this) {
      BmiCategory.underweight => AppBmiTheme.underweightAccentLight,
      BmiCategory.normal => AppBmiTheme.normalAccentLight,
      BmiCategory.overweight => AppBmiTheme.overweightAccentLight,
      BmiCategory.obeseClass1 => AppBmiTheme.obeseClass1AccentLight,
      BmiCategory.obeseClass2 => AppBmiTheme.obeseClass2AccentLight,
      BmiCategory.obeseClass3 => AppBmiTheme.obeseClass3AccentLight,
    };
  }
}
