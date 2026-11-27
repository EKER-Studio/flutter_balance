import 'package:flutter_test/flutter_test.dart';
import 'package:balance/core/presentation/theme/app_bmi_theme.dart';
import 'package:balance/features/weight/presentation/utils/bmi_category_localizer.dart';
import 'package:balance/l10n/localizations.dart';
import 'package:balance/l10n/app_localizations_en.dart';
import 'package:balance/features/weight/domain/bmi_category.dart';

void main() {
  final AppLocalizations l10n = AppLocalizationsEn();

  group('BmiCategoryX.localizedName', () {
    test('maps underweight to the localized string', () {
      expect(
        BmiCategory.underweight.localizedName(l10n),
        l10n.bmiCategoryUnderweight,
      );
    });

    test('maps normal to the localized string', () {
      expect(BmiCategory.normal.localizedName(l10n), l10n.bmiCategoryNormal);
    });

    test('maps overweight to the localized string', () {
      expect(
        BmiCategory.overweight.localizedName(l10n),
        l10n.bmiCategoryOverweight,
      );
    });

    test('maps obese class 1 to the localized string', () {
      expect(
        BmiCategory.obeseClass1.localizedName(l10n),
        l10n.bmiCategoryObeseClass1,
      );
    });

    test('maps obese class 2 to the localized string', () {
      expect(
        BmiCategory.obeseClass2.localizedName(l10n),
        l10n.bmiCategoryObeseClass2,
      );
    });

    test('maps obese class 3 to the localized string', () {
      expect(
        BmiCategory.obeseClass3.localizedName(l10n),
        l10n.bmiCategoryObeseClass3,
      );
    });

    test('returns distinct labels for distinct categories', () {
      final labels = BmiCategory.values
          .map((c) => c.localizedName(l10n))
          .toSet();
      expect(labels.length, BmiCategory.values.length);
    });
  });

  group('BmiCategoryX colors', () {
    test('maps every category to its dedicated light-mode tokens', () {
      expect(
        BmiCategory.underweight.chipBackgroundColor(isDark: false),
        AppBmiTheme.underweightBackgroundLight,
      );
      expect(
        BmiCategory.normal.chipBackgroundColor(isDark: false),
        AppBmiTheme.normalBackgroundLight,
      );
      expect(
        BmiCategory.overweight.chipBackgroundColor(isDark: false),
        AppBmiTheme.overweightBackgroundLight,
      );
      expect(
        BmiCategory.obeseClass1.chipBackgroundColor(isDark: false),
        AppBmiTheme.obeseClass1BackgroundLight,
      );
      expect(
        BmiCategory.obeseClass2.chipBackgroundColor(isDark: false),
        AppBmiTheme.obeseClass2BackgroundLight,
      );
      expect(
        BmiCategory.obeseClass3.chipBackgroundColor(isDark: false),
        AppBmiTheme.obeseClass3BackgroundLight,
      );
      expect(
        BmiCategory.underweight.chipContentColor(isDark: false),
        AppBmiTheme.underweightForegroundLight,
      );
      expect(
        BmiCategory.normal.chipContentColor(isDark: false),
        AppBmiTheme.normalForegroundLight,
      );
      expect(
        BmiCategory.overweight.chipContentColor(isDark: false),
        AppBmiTheme.overweightForegroundLight,
      );
      expect(
        BmiCategory.obeseClass1.chipContentColor(isDark: false),
        AppBmiTheme.obeseClass1ForegroundLight,
      );
      expect(
        BmiCategory.obeseClass2.chipContentColor(isDark: false),
        AppBmiTheme.obeseClass2ForegroundLight,
      );
      expect(
        BmiCategory.obeseClass3.chipContentColor(isDark: false),
        AppBmiTheme.obeseClass3ForegroundLight,
      );
    });

    test('maps every category to its dedicated dark-mode tokens', () {
      expect(
        BmiCategory.underweight.chipBackgroundColor(isDark: true),
        AppBmiTheme.underweightBackgroundDark,
      );
      expect(
        BmiCategory.normal.chipBackgroundColor(isDark: true),
        AppBmiTheme.normalBackgroundDark,
      );
      expect(
        BmiCategory.overweight.chipBackgroundColor(isDark: true),
        AppBmiTheme.overweightBackgroundDark,
      );
      expect(
        BmiCategory.obeseClass1.chipBackgroundColor(isDark: true),
        AppBmiTheme.obeseClass1BackgroundDark,
      );
      expect(
        BmiCategory.obeseClass2.chipBackgroundColor(isDark: true),
        AppBmiTheme.obeseClass2BackgroundDark,
      );
      expect(
        BmiCategory.obeseClass3.chipBackgroundColor(isDark: true),
        AppBmiTheme.obeseClass3BackgroundDark,
      );
      expect(
        BmiCategory.underweight.chipContentColor(isDark: true),
        AppBmiTheme.underweightForegroundDark,
      );
      expect(
        BmiCategory.normal.chipContentColor(isDark: true),
        AppBmiTheme.normalForegroundDark,
      );
      expect(
        BmiCategory.overweight.chipContentColor(isDark: true),
        AppBmiTheme.overweightForegroundDark,
      );
      expect(
        BmiCategory.obeseClass1.chipContentColor(isDark: true),
        AppBmiTheme.obeseClass1ForegroundDark,
      );
      expect(
        BmiCategory.obeseClass2.chipContentColor(isDark: true),
        AppBmiTheme.obeseClass2ForegroundDark,
      );
      expect(
        BmiCategory.obeseClass3.chipContentColor(isDark: true),
        AppBmiTheme.obeseClass3ForegroundDark,
      );
    });

    test('keeps all six foregrounds distinct in both themes', () {
      for (final isDark in [false, true]) {
        final colors = BmiCategory.values
            .map((category) => category.chipContentColor(isDark: isDark))
            .toSet();
        expect(colors.length, BmiCategory.values.length);
      }
    });

    test('keeps all six backgrounds distinct in both themes', () {
      for (final isDark in [false, true]) {
        final colors = BmiCategory.values
            .map((category) => category.chipBackgroundColor(isDark: isDark))
            .toSet();
        expect(colors.length, BmiCategory.values.length);
      }
    });

    test('adapts every category color to the theme brightness', () {
      for (final category in BmiCategory.values) {
        expect(
          category.chipContentColor(isDark: true),
          isNot(category.chipContentColor(isDark: false)),
        );
        expect(
          category.chipBackgroundColor(isDark: true),
          isNot(category.chipBackgroundColor(isDark: false)),
        );
      }
    });

    test('keeps chip content identical to the base foreground color', () {
      for (final category in BmiCategory.values) {
        for (final isDark in [false, true]) {
          expect(
            category.chipContentColor(isDark: isDark),
            category.baseColor(isDark: isDark),
          );
        }
      }
    });
  });

  group('BmiCategoryX spectrum colors', () {
    test('uses the dedicated light-mode accents for graphical segments', () {
      expect(
        BmiCategory.underweight.spectrumColor(isDark: false),
        AppBmiTheme.underweightAccentLight,
      );
      expect(
        BmiCategory.normal.spectrumColor(isDark: false),
        AppBmiTheme.normalAccentLight,
      );
      expect(
        BmiCategory.overweight.spectrumColor(isDark: false),
        AppBmiTheme.overweightAccentLight,
      );
      expect(
        BmiCategory.obeseClass1.spectrumColor(isDark: false),
        AppBmiTheme.obeseClass1AccentLight,
      );
      expect(
        BmiCategory.obeseClass2.spectrumColor(isDark: false),
        AppBmiTheme.obeseClass2AccentLight,
      );
      expect(
        BmiCategory.obeseClass3.spectrumColor(isDark: false),
        AppBmiTheme.obeseClass3AccentLight,
      );
    });

    test('reuses the bright foregrounds in dark mode', () {
      for (final category in BmiCategory.values) {
        expect(
          category.spectrumColor(isDark: true),
          category.baseColor(isDark: true),
        );
      }
    });

    test('keeps all six spectrum colors distinct in both themes', () {
      for (final isDark in [false, true]) {
        final colors = BmiCategory.values
            .map((category) => category.spectrumColor(isDark: isDark))
            .toSet();
        expect(colors.length, BmiCategory.values.length);
      }
    });
  });

  group('BmiCategory.fromBmi', () {
    test('classifies below 18.5 as underweight', () {
      expect(BmiCategory.fromBmi(18.49), BmiCategory.underweight);
    });

    test('classifies 18.5 boundary as normal', () {
      expect(BmiCategory.fromBmi(18.5), BmiCategory.normal);
    });

    test('classifies 24.9 as normal', () {
      expect(BmiCategory.fromBmi(24.9), BmiCategory.normal);
    });

    test('classifies 25.0 boundary as overweight', () {
      expect(BmiCategory.fromBmi(25.0), BmiCategory.overweight);
    });

    test('classifies 29.9 as overweight', () {
      expect(BmiCategory.fromBmi(29.9), BmiCategory.overweight);
    });

    test('classifies 30.0 boundary as obese class 1', () {
      expect(BmiCategory.fromBmi(30.0), BmiCategory.obeseClass1);
    });

    test('classifies 34.9 as obese class 1', () {
      expect(BmiCategory.fromBmi(34.9), BmiCategory.obeseClass1);
    });

    test('classifies 35.0 boundary as obese class 2', () {
      expect(BmiCategory.fromBmi(35.0), BmiCategory.obeseClass2);
    });

    test('classifies 40.0 boundary as obese class 3', () {
      expect(BmiCategory.fromBmi(40.0), BmiCategory.obeseClass3);
    });

    test('classifies high values as obese class 3', () {
      expect(BmiCategory.fromBmi(45.7), BmiCategory.obeseClass3);
    });

    test('classifies zero as underweight', () {
      expect(BmiCategory.fromBmi(0), BmiCategory.underweight);
    });
  });
}
