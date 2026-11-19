# Agent Configuration

This directory stores tool-agnostic skills in `.agents/skills/*/SKILL.md` that work standalone
alongside `AGENTS.md` (and optional `agents_project.md`) in any agent runtime.

When using OpenCode, companion custom agent personas may also live in `.opencode/agents/*.md`:

- `.opencode/agents/*.md` — optional registered OpenCode custom agents with YAML frontmatter
  (`description` and `mode`: `primary` for the orchestrator, `subagent` for specialists).
- `.agents/skills/*/SKILL.md` — auto-discovered skills that describe *how* to execute procedures.
  The generic project skills are `architecture-audit`, `unit-test-audit`, `i18n-audit`, and
  `dartdoc-cleanup`; the `flutter-*` skills are vendored from `flutter/agent-plugins` and must not be
  edited locally.

`AGENTS.md` and `agents_project.md` (when present) are the source of truth and override any agent or
skill instruction. `.agents/skills/README.md` documents skill precedence and the upstream sync
procedure.

## Registered agents

| Agent | Mode | Purpose |
| :--- | :--- | :--- |
| `architect` | primary | Orchestrates architecture audits and delegates implementation work. |
| `data-engineer` | subagent | Domain, data, persistence, and platform integrations. |
| `ui-engineer` | subagent | Presentation, state management, widgets, and accessibility. |
| `tester` | subagent | Verification pipeline and unit/widget/integration tests. |
| `devops` | subagent | Git hooks, CI/CD, scripts, and release configuration. |

To add or change an agent, edit the Markdown file in `.opencode/agents/`; OpenCode reloads agent
definitions when the file changes.
