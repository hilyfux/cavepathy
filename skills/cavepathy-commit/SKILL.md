# cavepathy-commit

**Trigger:** `/cavepathy-commit`

Generates compressed commit messages. Performs a scope gate before generating.

---

## Scope Gate (runs first, always in normal prose)

Examine the diff or staged changes:

1. Count distinct logical concerns (e.g., bug fix + refactor + new feature = 3 concerns).
2. If more than one logical concern is present:
   - Output a scope warning in **normal prose** (do not compress this warning).
   - Identify each concern clearly.
   - Ask the user to either split the commits or confirm they want a single combined message.
   - Do not generate the commit message until the user responds.
3. If scope is clean (one logical concern), proceed directly.

---

## Commit Message Format

```
<type>(<scope>): <compressed subject line>

<compressed body — only if diff needs context not obvious from subject>
```

**Types:** feat / fix / refactor / chore / docs / test / perf / ci

**Compression rules for subject line:**
- Max 72 characters
- Imperative mood ("add" not "added", "fix" not "fixes")
- Drop articles and filler
- No trailing period

**Compression rules for body (if present):**
- Full cavepathy compression (fragments OK)
- Only include if the why is non-obvious from the subject
- Separate from subject with blank line

---

## Examples

Single concern, no body needed:
```
feat(skills): add karpathy arbitration to primary skill
```

Single concern, body needed:
```
fix(hooks): prevent session-start injection on missing flag

Flag absence check was inverted; hook injected on every session regardless of active state.
```
