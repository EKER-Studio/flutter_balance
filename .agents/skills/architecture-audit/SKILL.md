---
name: architecture-audit
description: >
  Exhaustive 12-dimension technical and architectural audit of a Flutter application.
  Adapts to the project's declared or detected architecture (Clean Architecture, MVVM,
  Feature-First, Layer-First) and state management (Riverpod, BLoC/Cubit, Provider, etc.) in
  agents_project.md and pubspec.yaml, verifying layer boundaries, state-management anti-patterns,
  lifecycle disposal, persistence, dead code, security, and tests.
  Always use when the user says: "audyt architektury", "sprawdź architekturę",
  "audyt Riverpod", "audyt BLoC", "przegląd kodu", "sprawdź jakość kodu", "architektura",
  "architecture audit", "riverpod audit", "bloc audit", "code review".
---

# Skill: Flutter Architecture Audit

## Purpose & Objective

Execute an exhaustive, multi-dimensional technical audit of the codebase.
Evaluate adherence to the project's declared architecture (from `agents_project.md`, or the
architecture pattern observed in `lib/` if absent), state-management best practices,
database/persistence efficiency, security, and stability.
Focus strictly on factual code evidence, violations, stability risks, and concrete remediations.
No conversational padding or basic tutorial explanations.

## How to Analyze — Mandatory Constraints

- Analyze only files within the scope explicitly authorized by the user. When the user requests
  an audit of this repository, inspect the relevant workspace files; do not require the user to
  paste files that are already available in the workspace.
- If a required file is unavailable or outside the authorized scope, state:
  `NOT AVAILABLE — cannot verify` instead of assuming contents.
- Do NOT hallucinate file structures, implementations,
  or package behaviors not visible in the provided code.
- Do NOT suggest replacing the project's declared or established tech stack (read from
  `agents_project.md`, `pubspec.yaml`, and `lib/` structure — e.g. Clean Architecture or MVVM;
  Riverpod, BLoC/Cubit, or Provider; Isar, Drift, SQLite, or REST APIs). The existing architecture,
  state management, and persistence layer are fixed constraints, not negotiable design choices.
- Do NOT propose new features — audit only existing code.
- Do NOT audit third-party package internals.

If the provided codebase exceeds your context window, explicitly
state which dimensions were NOT fully analyzed rather than
producing incomplete findings silently — and persist that fact in
the state file so the next session picks up exactly where this one stopped.

Before starting Dimension 1, inspect `agents_project.md` (if present), `pubspec.yaml`,
`analysis_options.yaml`, the top-level directory structure of `lib/`, and any configured `l10n.yaml`,
CI workflow files, or verification/boundary scripts referenced by the project. Only flag a file as
missing if `agents_project.md` or the project's configuration expects it.

## Tech Stack Context

Detect the project's concrete architecture and tech stack from `agents_project.md` (if present),
`pubspec.yaml`, and the `lib/` directory layout:

| Layer          | Technology Context (Detected per Project)         |
|----------------|---------------------------------------------------|
| Architecture   | Detected pattern: Clean Architecture (`domain` / `data` or `infrastructure` / `presentation`), MVVM (`views` / `view_models` / `repositories` / `services`), Feature-First, Layer-First, or Simple |
| State Mgmt     | Detected stack: e.g. Riverpod (`@riverpod` / `ConsumerWidget`), BLoC/Cubit (`Bloc` / `Cubit` / `BlocBuilder`), Provider/ChangeNotifier, etc. |
| Persistence    | Local DB (e.g. Isar, Drift, SQLite, Hive, SharedPreferences) and/or remote APIs (REST, GraphQL, Firebase) |
| Async/React    | Streams, periodic/background timers, DB listeners, `ref.listen` / `BlocListener` |
| Localization   | `flutter_localizations` + `gen-l10n` (ARB files) or project l10n setup (if configured) |
| CI/CD          | Automated verification pipelines & CI/CD workflows (if configured) |
| Code Gen       | `build_runner` (state management, database schemas, `freezed`, JSON, if configured) |

## Audit Iteration Protocol

Prioritize findings in this strict order:

1. CRITICAL — Dimensions 1, 2, 3 (pipeline & architecture)
2. CRITICAL — Dimensions 4, 5, 10 (runtime stability & security)
3. CRITICAL — all remaining dimensions
4. All WARNING items
5. OPTIMIZATION items last

## State & Resumability

**MANDATORY** — the state/findings files on disk are the only persistent record; the chat
session is not.

### Lifecycle: Fresh Run vs Resume
- **Fresh Audit:** When the user requests a new audit (e.g. "zrób audyt", "sprawdź architekturę"),
  do not delete, clear, or overwrite existing `.audit-architecture/` data. If prior state exists,
  preserve it and ask before replacing it or choose a separate run-specific location.
- **Resume:** Only read an existing `state.md` and resume from its pointer if continuing
  an explicitly interrupted session.

### Execution Rules
- Write every finding to `.audit-architecture/findings.md` in full detail
  (ID, evidence, confidence, fix) as soon as it's found.
- Granularity: append after finishing each **file** within the current dimension.
- Keep chat output brief while working: one line per file, e.g.:
  `✅ D3, lib/features/... — 2 findings → findings.md`
- The exception is the final REQUIRED OUTPUT FORMAT report — read that in full, in chat.

Structure `.audit-architecture/state.md` as:
```
## Dimension progress
| # | Dimension | Status | Findings so far |
|---|---|---|---|
| 1 | CI/CD & Config Integrity | ✅ Done | 3 |
| 3 | State Management Anti-Patterns | ⏳ In progress | 2 |
| 4 | Lifecycle & Resource Mgmt | ⬜ Not started | - |

## Resume pointer
Next: Dimension 3, continue from lib/...
```

## Audit Dimensions — Execute All

### DIMENSION 1 — CI/CD & Configuration Integrity

- Verify CI workflows (e.g. `.github/workflows/*.yml`) and any local verification script declared in
  `agents_project.md` follow a valid step ordering.
- Confirm code generation (`build_runner`, `gen-l10n`, if configured) executes before analysis and tests.
- Flag missing secrets, unguarded env vars, or steps that silently pass on failure.
- Check if CI logs could accidentally expose `--dart-define` values or API keys.
- Audit `analysis_options.yaml`: verify linter rules and configured analyzer plugins (e.g.
  `riverpod_lint`, `bloc_lint`, `custom_lint`), and verify `exclude` patterns don't suppress
  production files.
- Audit `pubspec.yaml` (and `l10n.yaml` if present): verify code-gen config, flag `any` version
  constraints on non-dev deps, detect `dependency_overrides`.
- Verify architectural boundary checks (if configured in `agents_project.md` or scripts) run
  successfully on CI.

### DIMENSION 2 — Architecture & Layer Boundary Violations

Adapt checks to the project's declared or detected architecture (do not enforce Clean Architecture
abstractions such as `domain/` interfaces or `use_cases/` if the project uses MVVM or a pragmatic
2-layer structure):

- **Common (all architectures):**
  - Flag direct database queries, HTTP client calls, or persistence DTO/model parsing inside UI
    widgets (`build()` or widget callbacks).
  - Flag data sources, services, repositories, or domain classes holding `BuildContext` or making
    navigation/routing decisions.
  - Flag data/persistence layers importing presentation widgets or screens.
  - Honor any composition-root exceptions documented in `agents_project.md` (e.g. Riverpod
    repository providers watched by presentation notifiers).
- **If Clean Architecture (`domain/` layer exists):**
  - Verify zero imports of `package:flutter`, `dart:ui`, or UI-coupled state-management framework
    packages inside `domain/` (unless explicitly permitted in `agents_project.md`).
  - Confirm Data / Infrastructure classes implement Domain repository interfaces and `domain/` never
    imports `data/`, `infrastructure/`, or `presentation/`.
  - Verify views and state holders do not bypass Domain to import database collection/table classes,
    `*.g.dart` persistence schemas, or concrete repository implementations directly.
- **If MVVM / Feature-First / Layer-First (without a separate `domain/` layer):**
  - Verify Views / Screens interact with State Holders / ViewModels (`BLoC`, `Cubit`, `Notifier`,
    `ChangeNotifier`) rather than calling Services or DAOs directly.
  - Verify raw API/DB DTOs or platform payloads stay isolated in Services/Repositories instead of
    leaking into widget trees.

### DIMENSION 3 — State Management Anti-Patterns & Gaps

Apply checks matching the project's detected state-management framework:

- **Common (all stacks):**
  - Flag mutable states where immutable state is expected (prefer `sealed class` / `Equatable` /
    `freezed` / `final` fields with `copyWith`).
  - Detect UI side-effects (navigation, snackbars, dialogs) triggered inside `build()` — they must
    use declarative listener hooks (e.g. `ref.listen` / `ref.listenManual`, `BlocListener` /
    `BlocConsumer`) or explicit event callbacks.
  - Verify stream subscriptions, timers, and controllers inside state holders are released in the
    stack's teardown hook (`ref.onDispose()` in Riverpod, `close()` in BLoC/Cubit, `dispose()` in
    `ChangeNotifier`/controllers).
  - Flag business logic, parsing, or direct repository/DB calls inside widget `build()` or event
    callbacks that belong in a state holder, view model, or use case.
- **If Riverpod is used:**
  - Flag `ref.read()` used inside `build()` where a reactive dependency requires `ref.watch()`.
  - Flag `ref.watch()` used outside `build()` (e.g. in event handlers or async gaps).
  - Flag notifiers mutating state manually outside the documented pattern or bypassing `AsyncValue`
    when `agents_project.md` prescribes stream-driven / codegen notifiers.
- **If BLoC / Cubit is used:**
  - Flag `emit()` called after `isClosed` (missing `if (isClosed) return;` after async gaps).
  - Flag `BlocProvider(create: ...)` or `Cubit` instantiation inside `build()` where it recreates on
    rebuild, or missing disposal when created manually (`BlocProvider.value`).
  - Flag missing event concurrency handling (`transformer`, `droppable`, `restartable`, `concurrent`)
    where rapid user events can race or overwrite state.
  - Flag direct BLoC-to-BLoC coupling instead of coordinating via presentation listeners or shared
    repositories/streams.
- **If Provider / ChangeNotifier / other is used:**
  - Flag calling `notifyListeners()` after `dispose()`, missing `dispose()` overrides, or creating
    `ChangeNotifier` instances directly inside `build()` / `ChangeNotifierProvider.value`.

### DIMENSION 4 — Lifecycle & Resource Management

- Verify every `AnimationController`, `TextEditingController`, `ScrollController`,
  `FocusNode`, `PageController`, and `StreamSubscription` has a corresponding `dispose()`
  (widgets / `ChangeNotifier`), `close()` (BLoC/Cubit), or `ref.onDispose()` (Riverpod notifiers).
- Identify active periodic timers or stream listeners that fail to pause on
  `AppLifecycleState.paused` / `.inactive` where appropriate.
- Detect every `BuildContext` usage across an `await` boundary without a `mounted` guard.
- Flag `Navigator.of(context)`, `context.go/push`, or `ScaffoldMessenger` calls after async gaps
  without checking `mounted`.

### DIMENSION 5 — Database & Data Layer Inefficiencies

- **If a local database is used (e.g. Isar, Drift, SQLite, Hive):**
  - Flag synchronous database operations on the main UI thread.
  - Verify collections/tables used for sorted/filtered queries declare appropriate indexes.
  - Verify multi-object writes are wrapped in a single transaction (e.g. `writeTxn`, Drift
    `transaction`, SQLite `batch`/`transaction`).
- **Common (local DB and remote APIs/repositories):**
  - Detect N+1 query/request patterns inside loops.
  - Flag unbounded query or fetch calls without pagination or size limits where datasets can grow.
  - Confirm database/network/platform exceptions are caught at the Data/Service/Repository boundary
    and handled consistently with the project's error contract (typed domain `Failure` / `Result`,
    sealed error states, or documented typed exceptions).
  - Detect sensitive user data stored in plaintext without documented justification.

### DIMENSION 6 — Dead Code, Disconnected Views & Broken Flows

- Audit every screen, dialog, and bottom sheet for reachability from the primary user flow.
- Verify every declared route path (e.g. `GoRoute`, `AutoRoute`, `MaterialApp.routes`,
  `CupertinoApp.routes`) maps to an implemented screen; audit `redirect` / guard logic.
- Identify state holders (providers, notifiers, BLoCs, Cubits, ViewModels, controllers) whose state
  is emitted/exposed but never consumed by any widget.
- Detect `setState` calls mutating application/shared state that belongs in a state holder.
- Flag public methods, classes, or files with zero internal references.

### DIMENSION 7 — Robustness, Safety & Code Smells

*Hardcoded-string findings here are a triage signal only — use the `i18n-audit` skill for the full audit.*

- Flag empty `catch` blocks; flag bare `catch (e)` without logging or error mapping.
- Detect `double.parse()` / `int.parse()` without `tryParse` fallbacks.
- Flag forced `!` unwraps without an adjacent comment documenting the invariant.
- Flag `as TypeName` casts without prior type checks.
- Flag magic numeric literals in layout, styling, or animation duration not referenced via named constants.
- Detect `print()` / `debugPrint()` statements violating `AGENTS.md` / `agents_project.md` logging rules.
- Flag logging calls outputting sensitive user data or PII.

### DIMENSION 8 — Test Suite Assessment

*Use the `unit-test-audit` skill for iterative test writing.*

- Identify untested critical business paths.
- Flag critical state holders with zero unit test coverage (missing `ProviderContainer` /
  `blocTest` / `ChangeNotifier` / controller unit tests for the active stack).
- Verify repository and service/data-source unit tests exercise both success and failure paths.
- Flag tests using `expect(result, isA<SomeType>())` without asserting on content.
- Flag golden tests without a fixed viewport size or seeded locale (if golden tests exist).
- Flag tests using `Future.delayed` or real wall-clock timers/assertions instead of `FakeAsync` or
  deterministic synchronization.

### DIMENSION 9 — Documentation vs. Reality

- Flag features described as "fully implemented" that are missing, stubbed, or misconfigured.
- Flag architectural rules declared in `AGENTS.md` / `agents_project.md` / README / SECURITY docs
  that are actively violated in the codebase.
- Identify `TODO` / `FIXME` / `HACK` comments in code that contradict documentation claims.
- Flag discrepancies between documented API contracts and their actual implementations.

### DIMENSION 10 — Security & Data Privacy

- Detect sensitive user data stored in plaintext database collections/tables or unexcluded backup
  preferences without documented justification.
- If biometric/local auth (`local_auth`) is used, verify error paths handle all terminal cases and
  auth cannot be bypassed via direct route navigation.
- Detect hardcoded API keys, tokens, or secrets in any Dart or config file (outside documented
  public client keys).
- Flag logging calls outputting PII or sensitive user data outside debug-only/redacted guards.

### DIMENSION 11 — Dependency & Version Hygiene

- Flag `any` constraints on non-dev dependencies.
- Flag overly tight exact-version pins without documented justification.
- Detect `dependency_overrides` entries without a documented reason.
- Identify deprecated APIs in the active state-management/persistence stack (e.g. legacy Riverpod
  patterns or missing `part '*.g.dart'`, deprecated BLoC APIs like `mapEventToState` or
  `onTransition` misuse).
- Flag deprecated Flutter framework APIs (e.g. `WillPopScope` instead of `PopScope`).
- Flag packages in `dependencies` that should be in `dev_dependencies`.

### DIMENSION 12 — Platform, Layout & Accessibility

- Identify layouts vulnerable to `RenderFlex overflow` during keyboard appearance or
  system font scaling.
- Flag `Column`/`Row` with variable-length text without `Flexible` or `Expanded`.
- Flag hardcoded pixel values for spacing, font sizes, or touch targets where design tokens are
  expected. Minimum touch target: 48×48 logical pixels (Material spec).
- Verify all `MethodChannel` / platform calls implement error handlers on both Dart and native side.
- Flag interactive widgets missing `Semantics` labels (icon-only buttons, custom painters).
- Flag hardcoded `Color(0x...)` or `Colors.*` outside semantic theme tokens / `Theme.of(context)`.
- Verify `Theme.of(context)` or the project's semantic token extensions are used for all colors and text styles.

## Required Output Format

Generate the report in strict Markdown, in this exact order. Build every section from
`.audit-architecture/findings.md`'s cumulative findings — not just the current session.

---

## 🔴 AUDIT HEADER

| Field              | Value |
|--------------------|-------|
| Audit Round        | [N] |
| Overall Status     | [BLOCKED / WARNINGS / CLEAN] |
| Base Commit / PR   | [SHA, branch, or PR reference] |
| Detected Stack     | [Architecture, state management, persistence, routing, l10n] |
| Files Analyzed     | [N files explicitly provided/inspected] |
| Dimensions Covered | [list all; flag any marked NOT ANALYZED] |

## 📊 AUDIT SUMMARY DASHBOARD

| Dimension | Status | Critical | Warning | Opt |
|---|---|---|---|---|
| 1. CI/CD & Config | 🔴/✅ | N | N | N |
| 2. Architecture Boundaries | 🔴/✅ | N | N | N |
| 3. State Management Patterns | 🔴/✅ | N | N | N |
| 4. Lifecycle & Memory | 🔴/✅ | N | N | N |
| 5. Database & Data Layer | 🔴/✅ | N | N | N |
| 6. Dead Code & Navigation | 🔴/✅ | N | N | N |
| 7. Robustness & Safety | 🔴/✅ | N | N | N |
| 8. Test Suite | 🔴/✅ | N | N | N |
| 9. Docs vs Reality | 🔴/✅ | N | N | N |
| 10. Security & Privacy | 🔴/✅ | N | N | N |
| 11. Dependencies | 🔴/✅ | N | N | N |
| 12. Platform & Accessibility | 🔴/✅ | N | N | N |
| **TOTAL** | | **N** | **N** | **N** |

## 🚨 CRITICAL findings — use structure:
- **ID:** C-[N] · **Dimension:** · **File & Location:** · **Evidence:** · **Confidence:** · **Risk:** · **Fix:**

## ⚠️ WARNING findings — use structure:
- **ID:** W-[N] · **Dimension:** · **File & Location:** · **Issue:** · **Confidence:** · **Fix:**

## 💡 OPTIMIZATION findings:
- **ID:** O-[N] · **Dimension:** · **Suggestion:**

## ✅ WHAT IS CORRECT & WELL-IMPLEMENTED
## 🟡 CONSCIOUS TECH DEBT

## 🩹 VERDICT & PATCH

**Pipeline Status:** `BLOCKED` / `PASSING WITH WARNINGS` / `CLEAN`

Provide Option A (`.patch` snippet) when the fix is fully derivable from provided files.
Provide Option B (manual instructions) when a clean patch isn't safe to generate.
Never fabricate a diff against a file you don't have complete content for. Follow `AGENTS.md`
for scope, preservation of existing user changes, verification, and commit authorization; this
skill does not authorize destructive cleanup or commits before the required pipeline passes.

---

**If asked to apply patches:** treat patching as a separate task. Apply focused changes and follow
`AGENTS.md` for the complete verification pipeline and commit authorization; do not commit before
all required verification steps pass.
