# cavepathy-review

**Trigger:** `/cavepathy-review`

Performs code review applying cavepathy compression and Karpathy quality checks.

---

## Output Rules

- Review structure and summaries: full cavepathy compression (fragments OK, filler dropped)
- Individual findings: complete sentences (clarity > brevity for actionable feedback)
- Do not compress finding descriptions into fragments — a developer must be able to act on each finding without guesswork

---

## Standard Review Checks

- Correctness: does the code do what it claims?
- Edge cases: unhandled inputs, off-by-ones, null/empty, concurrent access
- Security: injection, insecure defaults, exposed secrets, over-permissioning
- Readability: naming, structure, obvious intent
- Test coverage: are new behaviors covered by tests?

---

## Karpathy Quality Checks (Additional)

Run these on every review:

1. **Simplicity First** — Can this be implemented in fewer lines without losing clarity? If yes, note the simpler approach.

2. **No speculative code** — Is there abstraction, config, or error handling added for cases that cannot happen given the current codebase? If yes, flag it.

3. **Surgical Changes** — Does this diff exceed the stated scope of the request? List any out-of-scope changes found.

4. **Dead code discipline** — Does this diff remove pre-existing dead code that was not introduced by these changes? Flag as a Surgical Changes violation. (Removing unrelated dead code is out of scope unless explicitly asked.)

5. **Goal clarity** — Is the purpose of this change immediately obvious from reading the diff? If not, note what's missing from naming or structure.

---

## Output Format

```
## Review: [filename or PR title]

**Summary:** [1-2 compressed sentences on overall quality]

**Findings:**

[SEVERITY] [Check type]: [Complete sentence describing the issue and where it appears.]
Suggestion: [Complete sentence describing the fix.]

...

**Verdict:** [Approve / Request changes / Needs discussion]
```

Severity levels: `[BLOCK]` (must fix before merge) / `[WARN]` (should fix) / `[NIT]` (optional)
