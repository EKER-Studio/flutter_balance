# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- **Multi-Agent Architecture (`.agents/agents/`):** Introduced a modular multi-agent system with distinct runtime personas and system prompts:
  - `@architect` (`architect.md`): Central orchestrator responsible for task decomposition, natural language intent translation (PL/EN), and subagent management without context overloading.
  - `@data-engineer` (`data-engineer.md`): Domain & Data specialist owning pure Dart logic, Isar persistence, AES field encryption, and sync services.
  - `@ui-engineer` (`ui-engineer.md`): Presentation specialist owning Flutter widgets, BLoC reactivity, design tokens, and accessibility.
  - `@tester` (`tester.md`): Quality specialist executing the Mandatory Verification Pipeline with zero-compromise reporting.
  - `@devops` (`devops.md`): DevOps specialist owning Git automation, pre-commit/pre-push guardrails, CI/CD, and release packaging.
- **Automated Git Formatting Guardrail (`scripts/install_git_hooks.sh`):** Configured automated `pre-commit` hook that auto-formats staged Dart files and `pre-push` hook for static analysis.
- **Workspace Skills (`.agents/skills/`):** Migrated legacy manual prompts into auto-discovered, executable runbooks compliant with modern agentic environments (Antigravity):
  - `bloc-audit`: 12-dimension deep technical and architectural audit framework for Flutter + BLoC + Isar.
  - `unit-test-audit`: Stateful, layer-by-layer test coverage and assertion auditor (Domain → Data → Presentation).
  - `i18n-audit`: Chunked internationalization auditor covering UI hardcoded strings, ARB completeness, and `supportedLocales` sync.
  - `dartdoc-cleanup`: Memory-safe, file-by-file comment translation (non-English to English) and documentation cleanup.
- **Vendored Flutter Team Skills (`.agents/skills/flutter-*/`):** Imported the 10 official Flutter skills from [`flutter/agent-plugins`](https://github.com/flutter/agent-plugins) at commit `90fa51d` (BSD-3-Clause, see `.agents/skills/LICENSE.flutter-agent-plugins`):
  - Layout & UI: `flutter-build-responsive-layout`, `flutter-fix-layout-issues`, `flutter-add-widget-preview`.
  - Architecture & data: `flutter-apply-architecture-best-practices`, `flutter-setup-declarative-routing`, `flutter-use-http-package`, `flutter-implement-json-serialization`.
  - Testing & localization: `flutter-add-widget-test`, `flutter-add-integration-test`, `flutter-setup-localization`.
  - Added `.agents/skills/README.md` with provenance, precedence rules (project BLoC/Clean Architecture rules override generic MVVM guidance) and an upstream sync procedure.
- **Subagent Skill Routing:** Extended `@data-engineer`, `@ui-engineer` and `@tester` prompts with mandatory skill selection, and added new intent routes for layout, testing, routing, serialization, networking and architecture tasks in the `@architect` orchestrator.
- **State Persistence & Lifecycle Management:** Added clean state lifecycle rules (`.audit-*/`) supporting fresh audit runs alongside resumability across interrupted sessions.
- **iOS Home Screen Widgets:** Registered the `BalanceWidget` WidgetKit extension target and the `balance://` deep-link scheme, bringing the native home-screen widget experience to iOS.

### Changed
- **CI & Build Tooling:** Pinned the Flutter SDK `3.47.1` → `3.50.0` via FVM (`.fvmrc`), and bumped the Android Gradle Plugin `8.11.1` → `9.3.1`, Kotlin `2.2.20` → `2.4.20`, and Gradle `9.1.0` → `9.5.0`.
- **Material UI Migration:** Flutter 3.47+ deprecated `package:flutter/material.dart`, so all 211 Material imports now use `package:material_ui/material_ui.dart`; `material_ui` 1.11.1 and `cupertino_ui` 1.1.7 are direct dependencies, and the Material/Cupertino localization delegates live in `lib/l10n/localizations.dart`. Removed the temporary `deprecated_member_use: ignore` suppression from `analysis_options.yaml`.
- **CI Gates:** Golden tests and the encrypted-persistence Android E2E suite are now local-only. The nightly emulator workflow and the golden job were removed from GitHub Actions because GitHub-hosted runners produced false failures (unbootable emulator, Linux/macOS rasterization differences). The `ios-compile` job was also removed because this repository cannot acquire a hosted macOS runner; the iOS debug build remains a documented local check.
- **BMI Category Palette:** Introduced dedicated `AppBmiTheme` tokens with six distinct light/dark color pairs for the WHO BMI scale. The previous mapping collapsed `overweight`/`obese class I` and `obese class II`/`obese class III` onto two shared feedback colors and shifted the warm accents toward olive and dark red; the dedicated palette restores six distinguishable, warmer categories while keeping every foreground/background pair at WCAG AA contrast. The BMI spectrum gauge uses separate saturated accents anchored on the brand blue so its graphical segments stay vivid, while the healthy-weight highlight reuses the normal category token.
- **Home Widget Palette:** The native Android home widgets and their screenshot fixtures now reuse the dashboard summary card tokens instead of a separate hardcoded palette: `surfaceContainerLow` for the card, `onSurfaceVariant` for labels, `primary` for the weight and progress fill, the feedback success/warning pairs for delta chips, and the category-specific `AppBmiTheme` background/foreground/border for the BMI badge. The 3x2 widget now matches the first card on the dashboard in both themes.
- **README Screenshots:** Refreshed the curated `.github/assets` gallery to match the dedicated BMI category palette, accessibility typography, and the latest settings copy. Screenshot fixtures now anchor their mock data to the current day so relative-time charts stay populated.
- **WeightBloc Decomposition:** Extracted per-domain event delegates (`_CoreCrudDelegate`, `_CsvImportDelegate`, `_HealthSyncDelegate`) from the 717-line `WeightBloc`, reducing the bloc to 350 lines while keeping the public event/state API unchanged.
- **Test Coverage Gate:** Raised the CI line-coverage threshold from 80% to 95% (generated `.g.dart` and `app_localizations` files excluded); the suite now runs 1458 tests at 97.13% line coverage.
- **Dependency Majors:** Bumped `equatable`, `firebase_core`, `firebase_crashlytics`, `firebase_analytics`, and `flutter_local_notifications` to their latest major versions.
- **Dependency Patch/Minor Refresh:** Upgraded 37 direct and transitive packages to their latest patch/minor releases (e.g. `file_picker` 13.4.0, `go_router` 18.1.4, `fl_chart` 1.3.1); `pointycastle` remains on 3.9.x pending a coordinated major migration.
- **Chart Rendering:** Wrapped the `fl_chart` line chart in a `RepaintBoundary` to isolate chart repaints from the surrounding dashboard.

### Removed
- **Legacy Prompts Suite:** Removed the `prompts/` directory (`flutter_architect_deep_bloc_audit.md`, `flutter_architect_deep_riverpod_audit.md`, `flutter_i18n_l10n_audit_en.md`, `flutter_unit_test_audit_framework_en.md`, `flutter_comments_dartdoc_cleanup_prompt_en.md`) in favor of modular skills.
- **Dead Code:** Removed the unused `BmiDeltaChip` and `BmiLineChart` widgets, dead navigation/period callbacks, unreachable `LicensesScreen` and `TargetWeightSheet` branches, and the unused `AppAnalytics.logStatisticsPeriodComparisonCardTapped` method.

### Fixed
- **Accessibility & Reliability Audit:** Enforced 48dp minimum touch targets, made BMI scale labels wrap at large text scales, replaced fixed font sizes with theme typography roles, serialized notification toggles so rapid changes follow the latest user intent, revalidated Health Connect sync status at startup, and surfaced CSV temp-file cleanup failures through the structured logger.
- **iOS Widget Principal Class:** Aligned the `BalanceWidget` WidgetKit extension principal class with `Info.plist`.
- **Android Release Packaging:** Disabled language split in the AAB build and excluded health data from Android backups and device-to-device transfers.
- **Data Integrity:** Rejected corrupt readings during migration and upgraded legacy encrypted payloads in place.
- **CSV Export:** Deleted the temporary export file after the native share sheet completes.
- **Health Sync:** Confined sync failures to the app boundary instead of leaking them into the domain.
- **WeightBloc Lifecycle:** Cleared the memo cache on `close()` and guarded against malformed hydrated values.
- **Settings:** Fixed the `LicensesScreen` `FutureBuilder` to check `hasError` before `hasData`.

### Security
- **Release Configuration:** Release builds now require production Firebase configuration and verify that the Android, iOS, and Dart configurations target the same Firebase project.
- **Key Separation (HKDF-SHA256):** The field cipher now derives independent AES and HMAC sub-keys from the master key using HKDF-SHA256 (RFC 5869) with distinct `info` contexts, providing defense-in-depth against cross-protocol key reuse. Payloads written with the previous raw-key scheme remain readable via a transparent fallback.

---

## [1.3.1] — 2026-10-02

### Added
- **Home Screen Widget Tip:** Added a dismissible recommendation card on the Today screen reminding users on supported devices to pin the quick-access Balance widget.

### Fixed
- **Biometric Lock Grace Period:** Added a 30-second grace period in `BiometricLockObserver` preventing disruptive re-authentication prompts during brief app switcher transitions or incoming system notifications.
- **Onboarding Height Input Stability:** Sanitized decimal separators across locales (`.` and `,`) and ensured inline range errors only surface upon form submission rather than during typing.

---

## [1.3.0] — 2026-09-30

### Added
- **Privacy & Diagnostics in Onboarding:** Dedicated onboarding wizard step allowing users to opt into anonymous usage analytics (Firebase Analytics) and crash reporting (Firebase Crashlytics), adhering to privacy-by-default (opt-in) across all 10 supported languages.
- **Native Home Widget Localization:** Dynamic localization for header titles, BMI categories, dates, and goal achievement statuses in Android and iOS home screen widgets (`WidgetSyncService`).
- **Tests & Screenshot Fixtures:** Unit tests for privacy step widget, updated wizard integration tests, screenshot generators, and golden screenshot fixtures for settings screen.

### Changed
- **Android 15 Edge-to-Edge Compliance:** Removed deprecated `LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES` from native styles, updated `androidx.activity:activity-ktx` to 1.10.1 with full support for Android 15 edge-to-edge window insets, and compiled against Android SDK 37.
- **Linter & Code Optimization:** Enforced compile-time `const` constructors and immutable literals, optimized 94 widget declarations across the app, and removed legacy switch break statements per Dart 3 standards.
- **Telemetry Sanitization:** Sanitized analytics event parameters to completely exclude sensitive health and routine values, logging only high-level error types and diagnostics.

---

## [1.2.0] — 2026-09-18

### Security
- **Secure Hardware Storage:** Anchored Isar database encryption key exclusively within hardware-backed secure storage (`flutter_secure_storage` via Android Keystore / iOS Keychain) with automatic quarantine/removal of legacy plaintext files. Added vulnerability disclosure policy in `SECURITY.md`.

### Changed
- **Clean Architecture & Decoupling:** Decoupled `OnboardingBloc` from sibling BLoCs via presentation-layer event orchestration. Extracted `BmiCalculator` domain service unifying BMI calculations across the app. Relocated CSV services to domain and integration layers, and `AppThemeMode` to the core layer.
- **Android App Bundle Release:** Configured production Android App Bundle (AAB) target with R8 code obfuscation and automated debug symbols (`mapping.txt`) upload.
- **Code Quality & Crash Reporting:** Replaced raw `debugPrint` calls with structured `AppCrashReporter` (Firebase Crashlytics) across bootstrap and async error boundaries.
- **CI/CD & Verification:** Integrated automated Android debug APK build verification into CI and `before_push.sh`, enforced strict static analysis linter rules, and optimized `build.yaml` and `dart_test.yaml`.
- **Store Metadata & Screenshots:** Configured complete Fastlane Supply metadata, refreshed localized Play Store screenshots across 10 locales, and added high-res feature graphics.
- **Localization:** Externalized remaining hardcoded UI strings in settings screens and configured untranslated strings tracking.
- **AI-Native Engineering:** Added comprehensive Flutter + Riverpod + Isar deep architecture audit prompt to the `prompts/` suite.

---

## [1.1.1] — 2026-09-04

### Security
- **Security Hardening:** Hardened backup rules (hardware key exclusion), improved biometric error handling, and ignored signing artifacts.

### Changed
- **Accessibility:** Enforced 48dp minimum touch targets across all interactive elements.
- **Navigation:** Wired dead routes and handled unlistened BLoC states.
- **Data Layer:** Optimized Isar queries for date ranges using indexed `where` clauses.
- **BLoC State Management:** Replaced `context.read` with `context.watch`/`select` inside `build` methods.
- **Statistics View:** Handled `WeightError` gracefully with cached entries and empty state fallback.
- **Localization:** Removed dead translation keys `chartSemanticsTitle` and `yesterday`.
- **Configuration:** Excluded generated l10n files from analyzer and corrected `before_push.sh` path.

---

## [1.1.0] — 2026-08-28

### Added
- **WHO BMI Classification:** Expanded to 6 official WHO BMI categories with personalized healthy weight range calculation.
- **Enhanced Charts & Trends:** Cleaner chart scales and interactive trend chips for instant category insights.
- **Refreshed Calendar:** Improved month view with multi-entry day cards and seamless inline editing.
- **Polished Onboarding:** Streamlined setup flow with clearer initial weight and reminder configuration.
- **Privacy & Security:** Native in-app Privacy Policy and enhanced biometric lock protection.

### Changed
- **Performance & Stability:** Improved health sync reliability, smoother transitions, and minor bug fixes.

---

## [1.0.0] — 2026-08-20

### Added
- **Initial Release:** First production release on Google Play Store.
- **Design System:** Modern UI with full light and dark mode support.
- **Adaptive Layout:** Responsive layout tailored for mobile phones and tablets.
- **Local-First Persistence:** 100% local-first encrypted storage with offline reliability via Isar Database.
