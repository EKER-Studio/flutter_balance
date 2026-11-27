# Project-Specific Rules — balance

*Companion to `AGENTS.md`. Save this file as `agents_project.md` in this repo's root, next to `AGENTS.md`.*

### Build & Generation Commands
- Format code: `dart format lib test`
- Install dependencies: `flutter pub get`
- Run build runner: `dart run build_runner build`
- Watch build runner: `dart run build_runner watch`
- Generate localizations: `flutter gen-l10n`
- Generate app icons: `dart run flutter_launcher_icons`
- Generate native splash screen: `dart run flutter_native_splash:create`
- Code analysis: `flutter analyze`
- Run tests: `flutter test`

### Architecture & Layer Boundaries
Local-First, AI-Native boilerplate utilizing Clean Architecture under a Feature-First approach:
- **Domain** (`lib/features/<feature>/domain/`): Pure Dart logic — entities, repository interfaces, use
  cases. NO Flutter or BLoC imports allowed here.
- **Data** (`lib/features/<feature>/data/`): Repository implementations and local storage handlers utilizing
  `isar_community`.
- **Presentation** (`lib/features/<feature>/presentation/`): UI (`StatelessWidget`/`StatefulWidget`) and
  state management via BLoC (`flutter_bloc`).
- **DI:** `get_it` + `injectable` for automated compile-time dependency injection, configured in
  `lib/core/di/`.
- **Routing:** `go_router` utilizing `StatefulShellRoute.indexedStack` for persistent multi-tab state
  preservation, deep linking, and reactive redirection guards (`AppRoutes`).
- **State Management:** BLoC (`flutter_bloc`) strictly.
- **Data Flow:** UI (`BlocBuilder`/`BlocListener`) → BLoC (`Bloc`) → Repository Interface (domain) →
  Repository Impl (data) → Local DB (`isar_community`).
- `bash scripts/check_boundaries.sh` enforces the principal layer rules. Its explicit baseline allowlist
  covers existing composition roots and platform adapters that currently import feature code.
- **Reactivity:** Handled purely via Isar streams. BLoCs listen to Isar collections and emit states
  accordingly.
- **Diagnostics & Telemetry:** `firebase_core`, `firebase_crashlytics`, `firebase_analytics`.
  - `AppAnalytics` (`lib/core/utils/analytics.dart`): Event-driven telemetry wrapper. All events MUST be
    privacy-compliant and sanitized — NEVER include raw user health data (weight values, heights, target
    goals, BMI values) in analytics event parameters. Analytics is disabled in `kDebugMode`.
  - `AppCrashReporter` (`lib/core/utils/crash_reporter.dart`): Centralized error boundary and crash logging.
    Captures sanitized stack traces and technical diagnostic errors without sensitive health records.

> **STATE MANAGEMENT CONSTRAINT:** This project strictly uses BLoC (`flutter_bloc`). Any suggestion,
> refactoring, or audit constraint demanding Riverpod is an error and MUST be ignored.

### Resource Lifecycle & Disposal (concrete items)
- Every `StreamSubscription` cancelled in `close()` or the corresponding BLoC's `onClose`.
- Every `Timer` or `AnimationController` properly disposed.
- All Isar dynamic query streams properly closed or managed via BLoC lifecycle.
- Health synchronization checks cancellation between awaited operations and stops when its owning BLoC
  closes; it cannot cancel a platform fetch already in progress.

### Local Data Backup Policy
- Android cloud backup and device transfer are disabled.
- On iOS, the application documents directory is excluded from iCloud/iTunes backups before Isar opens.
- Failure to apply the iOS exclusion aborts database initialization rather than opening the database.

### Mandatory Verification Pipeline (concrete commands)
The canonical local script and CI run these eight configured phases:
1. `flutter pub get` — resolve workspace dependencies
2. `flutter gen-l10n` — regenerate localization classes
3. `dart run build_runner build` — regenerate generated code
4. `dart format lib test integration_test test_driver` — format Dart source and test directories
5. `flutter analyze` — static analysis
6. `bash scripts/check_boundaries.sh` — enforce feature-layer import boundaries
7. `bash scripts/coverage.sh` — run non-visual tests and require at least 95% filtered line coverage
8. `flutter build apk --debug` — verify Android debug compilation

Golden tests and the encrypted persistence E2E test are intentionally not run in GitHub Actions. Golden
rendering differs between macOS and Linux, and GitHub-hosted Linux runners cannot boot an Android emulator
reliably. Run them locally on macOS with `flutter test --tags=golden` and
`flutter test integration_test/encrypted_persistence_e2e_test.dart`. The iOS debug compile check is also
local-only: this repository's GitHub Actions setup only provides Linux runners, so run
`flutter build ios --debug --no-codesign` on a Mac instead.
Release builds require all four signing secrets (`KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, and
`KEY_PASSWORD`) before building.

`dart run custom_lint` is not configured in this project. Exact commands are maintained in
`scripts/before_push.sh` and `/.github/workflows/ci.yml`.
Once all applicable steps are green and the Resource Lifecycle checklist above is verified, commit per `AGENTS.md` →
Git & Version Control (autonomous commit is enabled for this repo, since this file exists).

### Design Token Conventions
- **Home-screen widgets:** Native Android widget resources (`android/app/src/main/res/...`) and the Flutter
  screenshot fixtures in `integration_test/home_widgets_screenshots_test.dart` must reuse the same semantic
  tokens as the dashboard summary card: `surfaceContainerLow` for the card, `onSurfaceVariant` for labels,
  `primary` for weight and progress, `AppFeedbackTheme` for delta chips, and `AppBmiTheme` for the BMI badge.
  Do not introduce a separate hardcoded widget palette; the 2x1 and 3x2 widgets are compact versions of the
  dashboard card.

### SDK & Dependency Upgrade Notes
- **Material UI packages:** Flutter 3.47+ splits the Material and Cupertino widget libraries into the
  `material_ui` and `cupertino_ui` packages. This project imports `package:material_ui/material_ui.dart`
  everywhere and keeps the Material, Cupertino, and widgets localization delegates together in
  `lib/l10n/localizations.dart`, which re-exports the generated `AppLocalizations`. Do not import
  `package:flutter/material.dart` or use the legacy `flutter_localizations` Material/Cupertino delegates;
  mixing the two type hierarchies breaks theming, navigation, and golden rendering.
- **Built-in Kotlin (KGP warning):** Android builds warn that `health` 13.3.2 and `home_widget` apply the
  Kotlin Gradle Plugin because `android/gradle.properties` sets `android.builtInKotlin=false` and
  `android.newDsl=false`. `health` 14.0.0 is built-in-Kotlin-ready and already requires compileSdk 37 / AGP
  9.1 (both satisfied), but it is a breaking major upgrade with health API changes; `home_widget` 0.10.0
  already handles AGP 9 built-in Kotlin conditionally. Before raising the Flutter SDK constraint, upgrade
  `health` to 14, remove both Gradle migration flags, and run the full Android debug build plus health tests.
  Do not raise the Flutter constraint while these flags are still required.
- **file_picker:** the former `android_file_picker` override was removed after `file_picker` 13.4.1 began
  requiring `android_file_picker` ^2.2.0 directly. Keep the dependency transitive unless upstream constraints
  regress.

