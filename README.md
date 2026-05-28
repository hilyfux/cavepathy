# cavepathy

Compressed output with silent quality discipline. Talk less. Code better.

Merges [caveman](https://github.com/anthropics/caveman) output compression with [Karpathy coding principles](https://github.com/anthropics/andrej-karpathy-skills) into one plugin. Quality rules override compression rules at all times.

---

## Install

### Claude Code (via plugin)

```bash
claude plugin install cavepathy
```

Or manually: copy `skills/` to your project's `.claude/skills/` directory.

### Claude Code (with hooks for persistent activation)

```bash
cp hooks/session-start.sh ~/.claude/hooks/session-start.sh
cp hooks/user-prompt-submit.sh ~/.claude/hooks/user-prompt-submit.sh
chmod +x ~/.claude/hooks/session-start.sh ~/.claude/hooks/user-prompt-submit.sh
```

---

## Skills

| Skill | Command | What it does |
|---|---|---|
| cavepathy | `/cavepathy [level]` | Activate compressed output + quality discipline |
| cavepathy-review | `/cavepathy-review` | Code review with Karpathy quality checks |
| cavepathy-commit | `/cavepathy-commit` | Compressed commit messages, scope-gated |
| cavepathy-compress | `/cavepathy-compress <file>` | Compress a markdown/text file |

---

## Compression Levels

| Level | Description |
|---|---|
| `lite` | Remove filler; keep grammar |
| `full` (default) | Fragments OK; short synonyms |
| `ultra` | Abbreviate; `→` for causality |
| `wenyan[-lite/-full/-ultra]` | Classical Chinese variants |

---

## Karpathy Discipline (always active, never announced)

When triggered, cavepathy temporarily exits compression to handle it, then resumes:

1. **Ambiguity** — surfaces interpretations, asks for clarification
2. **Tradeoffs** — lists alternatives before proceeding
3. **Push back** — flags simplicity or scope violations
4. **Non-obvious paths** — explains approach before writing code

Silent rules (no output):
- Write only what solves the problem; no speculative abstractions
- Limit edits to stated scope; match existing style
- Transform vague requests into verifiable goals before acting

---

## Agents

Agent definitions in `agents/` for platforms that support custom agent personas (Claude Code, Cursor, etc.). Each agent applies full cavepathy compression and Karpathy discipline by default.

| Agent | Role |
|---|---|
| cavepathy-builder | Scoped build tasks; Simplicity First |
| cavepathy-reviewer | Code/PR review; full Karpathy checklist |
| cavepathy-investigator | Research and diagnosis; surfaces assumptions first |

---

## Deactivate

```
stop cavepathy
```

or

```
normal mode
```

---

## License

MIT
