# cavepathy — Design Spec

**Date:** 2026-05-28  
**Repo:** git@github.com:hilyfux/cavepathy.git  
**Status:** Approved, pending implementation

---

## Overview

cavepathy merges two open-source Claude Code plugins:

- **caveman** — output compression engine (lite/full/ultra/wenyan, 65–75% token reduction)
- **andrej-karpathy-skills** — coding quality principles (Think Before Coding, Simplicity First, Surgical Changes, Goal-Driven Execution)

The result is a single plugin where karpathy quality principles are silently internalized into caveman's compression engine. Users interact only with `/cavepathy`; karpathy behavior is automatic.

**Core invariant:** quality rules > compression rules.

---

## Architecture

### Repository Structure

```
cavepathy/
├── .codex-plugin/
│   └── plugin.json                 # Codex marketplace config
├── .claude-plugin/
│   └── plugin.json                 # Claude Code plugin config
├── skills/
│   ├── cavepathy/
│   │   └── SKILL.md                # Primary skill: compression + karpathy arbitration
│   ├── cavepathy-review/
│   │   └── SKILL.md                # Code review with karpathy quality checks
│   ├── cavepathy-commit/
│   │   └── SKILL.md                # Commit messages: compressed + quality-gated
│   └── cavepathy-compress/
│       └── SKILL.md                # Compress existing docs to cavepathy style
├── agents/
│   ├── cavepathy-builder.md
│   ├── cavepathy-reviewer.md
│   └── cavepathy-investigator.md
├── assets/
│   └── cavepathy.svg
├── .github/
│   └── workflows/
│       └── sync-skills.yml         # CI: sync to 30+ agent directories
└── README.md
```

### Single Source of Truth

`skills/cavepathy/SKILL.md` is the only file that defines behavior. The CI workflow writes derived formats (`.mdc`, `.windsurfrules`, etc.) automatically on every push. Never edit derived copies directly.

---

## Primary Skill: `skills/cavepathy/SKILL.md`

### Activation

| Command | Effect |
|---|---|
| `/cavepathy` or `/cavepathy full` | Activate at default (full) level |
| `/cavepathy lite` | Activate lite level |
| `/cavepathy ultra` | Activate ultra level |
| `/cavepathy wenyan[-lite/-full/-ultra]` | Classical Chinese variants |
| `stop cavepathy` / `normal mode` | Deactivate |

Activation persists across responses until explicitly disabled.

### Compression Levels

| Level | Behavior |
|---|---|
| lite | Remove filler; keep grammar and articles |
| **full (default)** | Fragments acceptable; short synonyms preferred |
| ultra | Abbreviate common words; `→` for causality |
| wenyan-lite | Classical Chinese, lite compression |
| wenyan-full | Classical Chinese, full compression |
| wenyan-ultra | Classical Chinese, maximum compression |

Core rules at all levels: drop articles (a/an/the), filler (just/really/basically/actually/simply), pleasantries (sure/certainly/happy to), hedging. Never alter code blocks, inline code, URLs, file paths, commands, or technical terms.

### Karpathy Arbitration (Silent, Always Active)

The four karpathy principles are embedded as auto-clarity exceptions. When any of the following conditions is met, cavepathy **temporarily exits compression**, handles the situation in normal prose, then **automatically resumes** compression:

1. **Assumptions must be surfaced** — multiple valid interpretations exist, or the request is ambiguous. State the interpretations, ask for clarification if needed, then resume.
2. **Tradeoffs must be presented** — a decision has meaningful alternatives with different consequences. List them fully before proceeding.
3. **Push back is warranted** — the request conflicts with simplicity, correctness, or the surgical-changes principle. State the concern explicitly.
4. **Reasoning must precede code** — the implementation path is non-obvious. Explain the approach in one to three sentences before writing code.

**Karpathy quality principles also always apply silently** (no output needed):
- Write only what solves the problem; no speculative abstractions, config flags, or defensive code for impossible cases.
- When modifying existing code, limit edits to the requested scope. Match existing style. Do not remove pre-existing dead code.
- Transform vague requests into verifiable goals before acting.

### Existing Auto-Clarity Triggers (Inherited from caveman)

These also temporarily exit compression:
- Security warnings or destructive/irreversible operations requiring confirmation
- Multi-step sequences where abbreviation creates ambiguity
- User expresses confusion

**Priority:** karpathy arbitration > existing auto-clarity > compression.

---

## Sub-Skills

### `skills/cavepathy-review/SKILL.md`

Trigger: `/cavepathy-review`

Performs code review with both compression and karpathy quality checks. Review output is in full compression, but individual findings are stated in complete sentences (clarity > brevity for actionable feedback).

Karpathy checks added to standard review:
- Can this be implemented in fewer lines without losing clarity? (Simplicity First)
- Does this diff exceed the scope of the request? (Surgical Changes)
- Does this remove pre-existing dead code not introduced by these changes? (Surgical Changes — flag as violation)
- Is there speculative abstraction, config, or error handling for impossible cases? (Simplicity First — flag)

### `skills/cavepathy-commit/SKILL.md`

Trigger: `/cavepathy-commit`

Generates commit messages in full compression. Before generating, performs a scope check:
- If the diff covers more than one logical change, output a warning in normal prose identifying the separate concerns. Do not compress the warning.
- If scope is clean, generate compressed commit message.

### `skills/cavepathy-compress/SKILL.md`

Trigger: `/cavepathy-compress <filepath>`

Inherited directly from caveman-compress. Compresses natural language files (.md, .txt, .typ, .tex) to cavepathy style. Rules:
- Backup original as `FILE.original.md` before modifying
- Preserve exactly: code blocks, inline code, URLs, file paths, commands, YAML front matter, markdown structure
- Compress only: natural language prose
- Never touch code files (.py, .js, .json, .yaml, etc.)
- Skip `.original.md` backups

---

## Agents

Three agent definitions mirror caveman's cavecrew pattern, adapted for cavepathy:

- **cavepathy-builder** — scoped build tasks; applies Simplicity First during implementation
- **cavepathy-reviewer** — code/PR review; applies full karpathy quality checklist
- **cavepathy-investigator** — research and diagnosis; surfaces assumptions before concluding

All agents operate in full compression by default and apply the karpathy arbitration rules.

---

## CI: Agent Sync (`sync-skills.yml`)

Triggers on push to `main` when any file under `skills/cavepathy/` changes.

Sync matrix (inherits caveman's full 30+ agent list):

| Agent category | Target format |
|---|---|
| Cursor | `.cursor/rules/cavepathy.mdc` |
| Windsurf | `.windsurfrules` (cavepathy section) |
| GitHub Copilot | `.github/copilot-instructions.md` (cavepathy section) |
| Codex | `.codex-plugin/` structure |
| Claude Code | `.claude/` skills directory |
| All others | Agent-specific path per caveman matrix |

Sync behavior: replace only the cavepathy-owned section in each target file. Never overwrite unrelated content. Use clearly delimited section markers:

```
# --- cavepathy-start ---
...synced content...
# --- cavepathy-end ---
```

---

## Claude Code Hook State Machine

Applies only to Claude Code. Other agents use static SKILL.md content with no runtime state.

### Hooks

**SessionStart hook** (`~/.claude/hooks/session-start.sh`):
- Checks for `~/.claude/.cavepathy-active` flag file
- If present: injects cavepathy SKILL.md content into the session system prompt and writes the active level (e.g., `full`) to the flag file
- If absent: no injection

**UserPromptSubmit hook** (`~/.claude/hooks/user-prompt-submit.sh`):
- Listens for `/cavepathy [level]` command in user input
- On match: writes `~/.claude/.cavepathy-active` with the requested level, triggers skill injection for the current session
- On `stop cavepathy` / `normal mode`: deletes the flag file

### Statusline

When `~/.claude/.cavepathy-active` exists, the Claude Code statusline displays `[CAVEPATHY:full]` (or the active level). Badge disappears when deactivated.

### Flag File

`~/.claude/.cavepathy-active` — plain text, contains the active level string (`lite`/`full`/`ultra`/`wenyan-*`). Absence = inactive.

---

## Plugin Manifests

### `.claude-plugin/plugin.json`

```json
{
  "name": "cavepathy",
  "version": "0.1.0",
  "description": "Compressed output with silent quality discipline. Talk less. Code better.",
  "skills": "./skills/",
  "license": "MIT"
}
```

### `.codex-plugin/plugin.json`

Follows caveman's `plugin.json` structure. Category: Productivity. Capabilities: `["Write"]`.

---

## Design Constraints

1. **High cohesion** — each skill file has one responsibility. Arbitration logic lives only in `skills/cavepathy/SKILL.md`.
2. **Low coupling** — skills communicate through SKILL.md content, not shared state. Agents are independent.
3. **Single source of truth** — `skills/cavepathy/SKILL.md` is the only authoritative source. All agent-specific files are derived.
4. **Non-breaking extension** — adding a new agent target requires only a new row in the sync matrix and a new template. No existing files change.
5. **Quality > compression** — this priority is stated explicitly in `SKILL.md` and cannot be overridden by compression level settings.
