---
name: i18n-audit
description: >
  Flutter translation, localization, and UI-text audit (ARB + flutter gen-l10n).
  Detects hardcoded UI strings, missing translation keys per locale, unused ARB keys,
  placeholder mismatches, and missing `supportedLocales` registration.
  Always use when the user says: "brakujące klucze tłumaczeń", "sprawdź tłumaczenia",
  "sprawdź teksty", "przetłumacz teksty", "audyt i18n", "l10n", "hardcoded strings",
  "teksty w aplikacji", "sprawdź angielski/polski w UI".
---

# Skill: Flutter i18n / L10n Audit

## Purpose & Objective

Execute an automated audit of Flutter internationalization (`.arb` files, `AppLocalizations`,
`supportedLocales`) across Categories A through E.
Workflow: **audit → fix → verify** until Definition of Done is reached.

---

## State Lifecycle & Memory Discipline

### Lifecycle: Fresh Run vs Resume
- **Fresh Audit:** Preserve existing `.audit-i18n/` findings. Ask before replacing them, or use a
  separate run-specific location for a new audit.
- **Resume:** Continue from `state.md` only when resuming an explicitly interrupted session.

### Execution Rules
**Rule 1 — Search, don't read.**
Default to `rg`/`grep` with `-n -C 1` instead of opening full files.

**Rule 2 — Process in bounded chunks.**
- **Category A:** one feature directory at a time (~150–250 lines max per chunk).
- **Category C:** batch keys in groups of ~25–30 per `rg` call:
  `rg -n "\.(key1|key2|...)\b" lib --glob '!**/l10n/generated/**' --glob '!**/*.g.dart'`
- **Category B:** read `.arb` files directly; batch if >150 keys.
- **Category E:** single-file check — always cheap.

**Rule 3 — Externalize state immediately.**
Maintain `.audit-i18n/state.md`, appending findings after each chunk:
```
## Config (from Round 0)
arb-dir: lib/l10n  |  template: app_en.arb  |  access: context.l10n.key

## Chunk checklist — Category A
- [x] lib/features/onboarding/  (3 findings)
- [ ] lib/features/dashboard/

## Findings — Category A
| # | Priority | File:line | Snippet | Proposed key | Status |
```
Split into per-category files (`findings-a.md`, `findings-c.md`, ...) if `state.md`
grows too large. `state.md` must always be the first thing you read.

**Rule 4 — Keep chat output brief:** one line per chunk, e.g.
`✅ lib/features/onboarding/ — 3 findings → state.md`. Full detail in the report only.

---

## Before You Start — Safety Check

Inspect the worktree before editing so existing changes are preserved. Do not stop solely because
it is dirty, and do not modify `.gitignore` or commit audit setup files unless the user asks.

---

## Round 0 — Configuration Recon

1. Inspect `l10n.yaml` (if present) to establish `arb-dir`, `template-arb-file`, and `output-class`.
   If `l10n.yaml` is absent, check `pubspec.yaml` and `lib/` for the project's localization tool
   (e.g. `gen-l10n` defaults, `easy_localization`, `slang`) before proceeding.
2. List every `*.arb` file in `arb-dir` (e.g. `app_<locale>.arb`, `intl_<locale>.arb`).
3. Confirm the access pattern (e.g. `context.l10n.key`, `AppLocalizations.of(context)?.key`).
4. Identify excluded paths: `*.g.dart`, `*.freezed.dart`, `l10n/generated`, `test/`, `build/`.
5. Build chunk queue for Category A; extract full key list from the template ARB file (`<template-arb-file>`) for Category C.
6. Create `.audit-i18n/state.md` with config summary + empty checklists.

---

## Priority Scale

- **Critical** — compile/runtime break or real user-visible gap (mismatched placeholders,
  locale in `supportedLocales` with no `.arb`, empty translation rendered in UI).
- **High** — breaks i18n consistency (hardcoded UI string, missing key in target language).
- **Medium** — technical debt, no immediate user impact (dead key, identical source/target locale value).
- **Low** — cosmetic (inconsistent key ordering).

---

## Audit Categories

### A. Hardcoded strings (missing i18n)

**Suspect locations:** `Text('...')`, `hintText:`, `labelText:`, `tooltip:`, dialogs,
snackbars, `AppBar(title: Text('...'))`, form validation messages.

**Exclude:** `debugPrint`/`log`, `Key('...')`, route names, asset paths, URLs, single
punctuation, strings in comments/tests. Proper nouns: flag as "needs confirmation".

For each finding: file:line, snippet, proposed `lowerCamelCase` ARB key.

### B. Translation completeness

For every locale `*.arb` vs `<template-arb-file>`:
1. **Missing keys** → propose translation immediately (tag `needs-native-review: true`).
2. **Empty values** → propose translation (tag `needs-native-review: true`).
3. **Suspiciously identical values** → flag "needs manual review".
4. **Mismatched placeholder metadata** → **Critical**.

### C. Unused keys (dead translations)

Batch-search every key from `<template-arb-file>` in `lib/` (~25–30 keys per `rg` call).
Zero hits → candidate for removal. Don't auto-remove dynamically-built keys.
Remove confirmed-dead keys from **all** `.arb` files simultaneously, including `@key` blocks.

### D. ARB structural consistency

Report while doing A–C:
- keys in a target file missing from `<template-arb-file>` (orphan),
- duplicate keys within one file,
- inconsistent ordering (optional suggestion).

### E. Locale registration (`supportedLocales`)

Find `MaterialApp`/`MaterialApp.router`/`CupertinoApp`/`CupertinoApp.router` and compare:
1. `.arb` exists but not in `supportedLocales` → **High**.
2. In `supportedLocales` but no `.arb` → **Critical**.
3. `AppLocalizations.delegate` missing from `localizationsDelegates` → **Critical**.

---

## Iterative Process (rounds)

**Round 1 — Audit.** Read and report only. Zero code changes. Output: report below.

**Round 2 — Fix.** Apply fixes: externalize strings, fill translations, remove dead keys,
fix placeholders. One chunk → verify → next chunk. Do not commit during per-chunk processing;
follow `AGENTS.md` for the required verification pipeline and commit authorization.

**Round 3 — Verify.** Re-run A, B, C, E heuristics from scratch and run the complete
verification pipeline from `agents_project.md` (or `AGENTS.md` if `agents_project.md` is absent). Repeat Round 2 for any remaining issues.

---

## Report Format

```
## Round N — [Audit/Fix/Verify]

### A. Hardcoded strings
| # | Priority | File:line | Snippet | Proposed key | Status |

### B. Translation completeness
| # | Priority | Key | Language | Issue | Status |

### C. Unused keys
| # | Priority | Key | Occurrences in lib/ | Status |

### D. Structural consistency
| # | Priority | Description | Status |

### E. Locale registration
| # | Priority | Language | Issue | Status |

### Needs manual review
| # | Category | Key/Location | Why it needs a decision |

### Round summary
Critical: X | High: Y | Medium: Z | Low: W | Fixed: A | Remaining: B
```

---

## Safety Rules

- Never delete a key from `.arb` if there's even one uncertain (dynamic) reference.
- Never overwrite an existing, non-empty translation without explicitly flagging it.
- Make `.arb` changes symmetrically across all languages in one step.
- Always add `@key` metadata block when adding a new key.
- Tag every self-proposed translation `needs-native-review: true`.
- Do not commit per chunk. Follow `AGENTS.md` after the complete change passes the required
  verification pipeline.

---

## Definition of Done

1. No text literals reach the UI outside of justified exceptions.
2. Identical key set across every `.arb`, no empty values, no placeholder drift.
3. Every key in `<template-arb-file>` has at least one confirmed usage in `lib/`.
4. `flutter gen-l10n` runs clean.
5. `.arb` file set matches `supportedLocales` exactly; `AppLocalizations.delegate` is registered.
6. Every "needs manual review" item explicitly resolved.
7. The complete verification pipeline from `agents_project.md` (or `AGENTS.md` if `agents_project.md` is absent) passes.
